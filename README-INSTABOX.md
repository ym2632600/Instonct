# Instonct on InstaBox

A no-root Docker deployment for the free InstaBox Linux microVM is maintained on the
`feat/instabox-deployment` branch.

Start with the [InstaBox deployment guide](docs/instabox.md). It explains the
container layout, persistent volumes, first Telegram setup, resource limits, and
important limitations when the VM is paused.

The default deployment uses Telegram long polling and an external model API. It does
not require public inbound ports, a bank card, a local LLM, sudo, or systemd.
