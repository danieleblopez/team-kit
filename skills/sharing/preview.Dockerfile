# Tools to check a built PDF: page count, page images, contact sheets. Built once, reused.
FROM alpine:3.20
RUN apk add --no-cache poppler-utils imagemagick
WORKDIR /work
