#!/usr/bin/env bash
# Fails when the mirror's reporter differs from the github-mirror template.
exec cmp .github/workflows/report.yml github-mirror/report.yml
