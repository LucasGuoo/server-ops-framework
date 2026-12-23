[中文](README.md) · **English** · [MIT License](LICENSE)

# Server Ops Framework

Which services are running? Which ports are reachable? Where is the last backup? This template keeps the answers for one Linux server in a Git repository, alongside the commands and dates needed to check them again.

## Try it locally

Download and extract the ZIP. Run this from the repository root with Python 3.

```sh
python3 scripts/validate-ops.py
```

On Windows, use `py -X utf8 scripts/validate-ops.py`. The blank template contains placeholders, so warnings are expected. The validator checks local files only.

Pick one service. Follow its [project record](projects/_TEMPLATE.md) to the [network inventory](ops/network.json) and [recovery procedure](runbooks/_TEMPLATE.md). Can another person tell how to restore it?

## Try a duplicate entry

In a fresh copy of the blank template, put this example in [ops/projects.json](ops/projects.json). The fictional daily report service is still in planning, so its verification date is empty.

```json
{
  "version": 1,
  "projects": [
    {"id": "digest", "status": "planned", "last_verified": null}
  ]
}
```

Run the check above. The last line should read `ops validation passed`. Add a second copy of the same object to the array and run it again. The validator reports `duplicate digest`. To find out whether the report actually ran today, check the scheduler logs.

[More field examples](ops/README.md) · [Project inventory](projects/README.md)

## Set up a private copy

Use a fresh directory and a private remote for each server. Follow the [setup checklist](SETUP.md). Keep credentials out of Git and document how to obtain them. Review the [agent instructions](AGENTS.md), [operating rules](docs/constitution.md) and [document lifecycle](docs/doc-lifecycle.md) before working on a live system.

Only run [verify-ops.sh](scripts/verify-ops.sh) on the intended host with authorization. Compare the results with the records. Update `last-verified` only for facts you checked. Keep raw output private.

## Find a record

| Question | Start here |
| --- | --- |
| What machine is this? | [Asset card](ASSET.md) · [Runtime baseline](baseline/README.md) |
| What runs here? | [Projects](projects/README.md) · [Service inventory](ops/projects.json) |
| What can reach it? | [Network](network/README.md) · [Integrations](integrations/README.md) |
| How do I recover it? | [Backups](data/README.md) · [Runbooks](runbooks/README.md) |
| What changed and why? | [Changes](changes/README.md) · [Incidents](incidents/README.md) · [Strategy](strategy/README.md) |

The detailed templates and operating rules are in Chinese. The [agent skill](skills/server-ops-guard/SKILL.md) helps an assistant follow the repository’s procedures.
