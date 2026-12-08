#!/usr/bin/env python3
"""Sum Claude Code token usage per model (and per session/agent) from transcript JSONL files.
Usage: usage_by_model.py SINCE_ISO [ROOT] [--price] [--files] [--roles] [--session=<session-id prefix>]
   e.g. 2026-11-15T15:00:00. --session keeps one session and its subagents.
Dedupes assistant messages by message id (a streamed message is logged more than once)."""
import sys, json, glob, os, collections, datetime as dt
since = dt.datetime.fromisoformat(sys.argv[1]).replace(tzinfo=dt.timezone.utc) if len(sys.argv) > 1 else None
root = sys.argv[2] if len(sys.argv) > 2 else os.path.expanduser('~/.claude/workspaces')
F = ('input_tokens', 'cache_creation_input_tokens', 'cache_read_input_tokens', 'output_tokens')
# $/MTok: input, output, cache_read (claude-api skill table, cached 2026-11-03).
# Cache writes assumed at the usual multipliers: 1.25x input (5m), 2x input (1h). Not verified per model.
PRICES = {
    'claude-opus-5-5':   (4.00, 20.00, 0.20),
    'claude-fable-5-2':  (8.00, 40.00, 0.20),
    'claude-sonnet-5-5': (2.00, 10.00, 0.10),
    'claude-haiku-5-5':  (0.10, 0.50, 0.01),
}
by_model = collections.defaultdict(lambda: collections.Counter())
by_file = collections.defaultdict(lambda: collections.Counter())
by_agent = collections.defaultdict(lambda: collections.Counter())   # (role, desc, file) per model
agent_rounds = collections.Counter()

def agent_info(path):
    """Role and description of a transcript: subagents carry a .meta.json beside them."""
    meta = path[:-len('.jsonl')] + '.meta.json'
    if os.path.exists(meta):
        try:
            m = json.load(open(meta))
            return m.get('agentType') or 'agent', (m.get('description') or '')[:40]
        except ValueError:
            pass
    return 'session', os.path.basename(path)[:8]
seen = set()
sess = next((a.split('=',1)[1] for a in sys.argv if a.startswith('--session=')), None)
for path in glob.glob(os.path.join(root, '**', '*.jsonl'), recursive=True):
    if since and dt.datetime.fromtimestamp(os.path.getmtime(path), dt.timezone.utc) < since:
        continue
    if sess and sess not in path:
        continue
    role, desc = agent_info(path)
    with open(path, errors='replace') as fh:
        for line in fh:
            if '"type":"user"' in line and '"tool_result"' not in line and '"isMeta":true' not in line:
                agent_rounds[path] += 1
            if '"usage"' not in line:
                continue
            try:
                d = json.loads(line)
            except ValueError:
                continue
            m = d.get('message') or {}
            u = m.get('usage')
            if not isinstance(u, dict):
                continue
            ts = d.get('timestamp')
            if since and ts and dt.datetime.fromisoformat(ts.replace('Z', '+00:00')) < since:
                continue
            key = (m.get('id'), d.get('requestId'))
            if key[0] and key in seen:
                continue
            seen.add(key)
            model = m.get('model') or '?'
            for f in F:
                by_model[model][f] += u.get(f) or 0
            cc = u.get('cache_creation') or {}
            by_model[model]['cw_1h'] += cc.get('ephemeral_1h_input_tokens') or 0
            by_model[model]['cw_5m'] += cc.get('ephemeral_5m_input_tokens') or 0
            by_model[model]['calls'] += 1
            for f in F:
                by_agent[(role, desc, path, model)][f] += u.get(f) or 0
            cc2 = u.get('cache_creation') or {}
            by_agent[(role, desc, path, model)]['cw_1h'] += cc2.get('ephemeral_1h_input_tokens') or 0
            by_agent[(role, desc, path, model)]['cw_5m'] += cc2.get('ephemeral_5m_input_tokens') or 0
            by_agent[(role, desc, path, model)]['calls'] += 1
            rel = os.path.relpath(path, root)
            by_file[(rel, model)]['output_tokens'] += u.get('output_tokens') or 0
            by_file[(rel, model)]['in_total'] += sum(u.get(f) or 0 for f in F[:3])
print(f"{'model':28} {'calls':>6} {'input':>10} {'cache_write':>12} {'cache_read':>13} {'output':>10}")
for model, c in sorted(by_model.items(), key=lambda kv: -kv[1]['output_tokens']):
    print(f"{model:28} {c['calls']:6} {c['input_tokens']:10} {c['cache_creation_input_tokens']:12} {c['cache_read_input_tokens']:13} {c['output_tokens']:10}")
def dollars(model, c):
    pr = PRICES.get(model)
    if not pr:
        return None
    i, o, r = pr
    cw_other = c['cache_creation_input_tokens'] - c['cw_1h'] - c['cw_5m']
    return (c['input_tokens'] * i + c['output_tokens'] * o + c['cache_read_input_tokens'] * r
            + c['cw_5m'] * i * 1.25 + (c['cw_1h'] + cw_other) * i * 2) / 1e6
if '--price' in sys.argv:
    rows = [(m, dollars(m, c)) for m, c in by_model.items()]
    total = sum(d for _, d in rows if d)
    print('\nprice-weighted (API list prices, a proxy for quota, not the quota itself):')
    for m, d in sorted(rows, key=lambda r: -(r[1] or 0)):
        if d is not None:
            print(f"{m:28} ${d:9.2f}  {100*d/total:5.1f}%")
if '--roles' in sys.argv:
    per_role = collections.Counter()
    rows = []
    for (role, desc, path, model), c in by_agent.items():
        d = dollars(model, c) or 0
        per_role[(role, model)] += d
        rows.append((d, role, model, desc, c['calls'], agent_rounds[path]))
    total = sum(per_role.values()) or 1
    print('\nby role (price-weighted):')
    for (role, model), d in sorted(per_role.items(), key=lambda kv: -kv[1]):
        print(f"{role:14} {model:20} ${d:8.2f}  {100*d/total:5.1f}%")
    print('\nby agent (price-weighted):')
    for d, role, model, desc, calls, rounds in sorted(rows, reverse=True)[:30]:
        if d:
            print(f"${d:7.2f}  {role:12} {model:18} calls={calls:4}  {desc}")
if '--files' in sys.argv:
    print('\ntop transcripts by input+cache:')
    for (rel, model), c in sorted(by_file.items(), key=lambda kv: -kv[1]['in_total'])[:25]:
        print(f"{c['in_total']:12} in  {c['output_tokens']:9} out  {model:20} {rel[-90:]}")
