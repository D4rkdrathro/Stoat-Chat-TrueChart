---
title: Installation Notes
---

## Requirements

A Gateway API route (`route.main`) is required to be configured. Stoat Chat is served on a single hostname, and the chart's route rules split the paths between the services (`/api`, `/ws`, `/autumn`, `/attachments`, `/january`, `/gifbox`, `/livekit`, `/ingress`; everything else goes to the web client). `ingress.main` is not configured by this chart.

An S3-compatible object storage is required. It is **not** bundled with the chart, and the chart refuses to render when it is not configured. See [S3 Storage](#s3-storage).

:::note

The chart ships MongoDB and Valkey through the `common` dependencies and a RabbitMQ StatefulSet of its own. These need no configuration to get started.

:::

## Stoat Chat Configurations

### Required

The values below have no usable defaults and must be set. If one is missing, `helm template` fails with a message naming it.

```yaml
// .Values
route:
  main:
    enabled: true
    gateway: my-gateway
    gatewayNamespace: gateway-namespace
    hostnames:
      # The first hostname becomes the public URL of the whole app
      - stoat.domain.com

stoat:
  secrets:
    vapidPrivateKey: ""
    vapidPublicKey: ""
    encryptionKey: ""
    livekitKey: ""
    livekitSecret: ""
    rabbitmqPassword: ""
  s3:
    endpoint: https://s3.example.com
    region: us-east-1
    bucket: stoat
    accessKey: ""
    secretKey: ""
    pathStyle: true
```

| Value | What it is | How to generate it |
| --- | --- | --- |
| `stoat.secrets.vapidPrivateKey` | Web Push (VAPID) private key | Generate a key pair with the config script from the Stoat [self-hosted](https://github.com/stoatchat/self-hosted) repository |
| `stoat.secrets.vapidPublicKey` | Web Push (VAPID) public key | Same key pair as above |
| `stoat.secrets.encryptionKey` | Encrypts stored files | `openssl rand -base64 32` |
| `stoat.secrets.livekitKey` | LiveKit API key (only when voice is enabled) | `openssl rand -hex 6` |
| `stoat.secrets.livekitSecret` | LiveKit API secret (only when voice is enabled) | `openssl rand -hex 24` |
| `stoat.secrets.rabbitmqPassword` | Password of the RabbitMQ user | Any strong password, for example `openssl rand -hex 16` |

:::warning

The file encryption key must be **standard** base64, which is what `openssl rand -base64 32` produces. A URL-safe key (one containing `-` or `_`) makes the file server panic on start. The key cannot be changed once files have been uploaded, because existing files can no longer be read. Back it up.

:::

### S3 Storage

Stoat stores every upload (attachments, avatars, emoji, banners) in S3. There is no local-disk fallback: without S3, uploads fail. You can use any S3-compatible service, such as Backblaze B2, AWS S3, or a self-hosted MinIO (or a fork of it).

The bucket must already exist. The chart does not create it.

```yaml
// .Values
stoat:
  s3:
    # Full URL of the S3 API endpoint
    endpoint: https://s3.us-west-004.backblazeb2.com
    # Region name, as the provider names it
    region: us-west-004
    bucket: stoat
    accessKey: ""
    secretKey: ""
    # true for most providers (including Backblaze B2), false for MinIO
    pathStyle: true
```

For Backblaze B2, the endpoint is listed on the "Buckets" page, the region is the part of the endpoint after `s3.`, the access key is the application key's `keyID`, and the secret key is the application key itself. `pathStyle` should be `true`.

### Optional

```yaml
// .Values
stoat:
  # Require an invite code to register
  registration:
    inviteOnly: true
    # Codes created on startup. A code stays valid until it is deleted from the database.
    inviteCodes:
      - my-first-code

  # Email. Leave host empty to disable it
  smtp:
    host: ""
    port: 465               # implicit TLS. Port 587 (STARTTLS) does not work, see the note below
    username: ""
    password: ""
    from: ""
    replyTo: ""
    useTLS: null            # true for implicit TLS, unset to use Stoat's default

  # hCaptcha on sign-up. Both keys are required together
  captcha:
    sitekey: ""
    secretKey: ""

  # gifbox.me API key. Without it the GIF picker does not work
  secrets:
    tenorKey: ""

  # Voice and video calls and screen sharing
  voice:
    enabled: true
    udpPortStart: 50000
    udpPortEnd: 50100

  # Use an existing RabbitMQ instead of the bundled one
  rabbitmq:
    username: stoat
    external:
      host: ""
      port: 5672

  # Raw TOML appended to the end of Revolt.toml, for settings the chart does not expose
  extraConfig: ""
```

#### Invite codes

With `inviteOnly: true` and no `inviteCodes`, nobody can register. Either add at least one code or set `inviteOnly: false`.

A small container in the API pod creates the codes in the database when it starts. A code that already exists is left alone, so restarting the pod does nothing. Codes must be URL-safe (letters, digits, `-`, `_`) and must not contain commas. A code can be used through the sign-up link `https://stoat.domain.com/login/create/<code>`.

:::note

Stoat records which account claimed a code (`used` and `claimed_by`), but with the backend version this chart was tested with (`v0.16.6`) it does not refuse a code that has already been used. Treat every code as reusable: it stays valid until it is deleted from the database.

:::

Removing a code from `inviteCodes` does **not** remove it from the database. To revoke a code, delete it with `mongosh`, using the connection string stored in the chart's `invites` Secret:

```js
db.account_invites.deleteOne({ _id: "my-first-code" })
```

If you later add the same code to `inviteCodes` again, it is created again as a new, unused code.

#### Email

When `stoat.smtp.host` is set, Stoat expects new accounts to verify their email address. When it is empty, no verification is done. If `host` is set, `username`, `password` and `from` are required, even for a relay that does not need authentication.

:::note

`from` (and `replyTo`, if you set it) must be a full email address such as `noreply@example.com`. A value without a domain makes the API panic, and it only does so when the first email is sent, not at start-up.

In testing, Stoat connected to the mail server with implicit TLS. Use the port your provider documents for that, usually `465`. Port `587` expects a STARTTLS upgrade, and fails with `wrong version number` in the API log. This differs from charts where `useTLS` means STARTTLS, such as Authentik. Changing `useTLS` made no difference on port `587`. If your provider only supports STARTTLS, Stoat may not be able to use it.

:::

#### Extra configuration

`stoat.extraConfig` is appended to the generated `Revolt.toml` as-is. It is not validated: a mistake shows up as a start-up error in the services, not as a failed render. Do not repeat tables the chart already writes, or Stoat fails to parse the file:

- `[database]`, `[rabbit]`, `[hosts]` and `[hosts.livekit]`
- `[files]`, `[files.s3]` and `[pushd.vapid]`
- `[api.registration]`, `[api.smtp]` and `[api.security]` (when a GIF key is set)
- `[api.security.captcha]` and `[api.livekit.nodes.worldwide]`

The `[features.limits.*]` tables are safe to set here, for example to change upload sizes or video resolution.

```yaml
// .Values
stoat:
  extraConfig: |
    [features.limits.default.file_upload_size_limit]
    attachments = 50_000_000
```

### Voice

Voice and screen sharing use LiveKit. Signaling goes through the route like everything else, but the media itself does not: LiveKit exposes its own LoadBalancer Service, and clients connect to it directly.

The following ports of the LoadBalancer IP must be reachable from your users:

- TCP `7881`
- UDP `50000`-`50100` (adjust with `stoat.voice.udpPortStart` and `stoat.voice.udpPortEnd`)

If you have a router in front of the cluster, forward these ports to the LoadBalancer IP. LiveKit asks a STUN server for its public address, so the cluster needs outbound internet access.

If your cluster uses MetalLB, request a fixed address with the usual integration:

```yaml
// .Values
service:
  livekit:
    integrations:
      metallb:
        enabled: true
    loadBalancerIP: 192.168.1.50
```

If the Service stays at `<pending>`, calls connect to the signaling server and then fail with "could not establish pc connection".

To run without voice, set `stoat.voice.enabled: false`. The LiveKit and voice ingress workloads, their Services and their routes are then not rendered.

### Storage

```yaml
// .Values
persistence:
  rabbitmq:
    enabled: true
```

RabbitMQ keeps a small queue volume. MongoDB holds all accounts, servers and messages, so it is the one to back up. Its persistence, and the one of Valkey, are configured through the `dependencies` of the `common` chart.

### Images

The web client image (`image.tag`) is tagged with a commit hash, not a version. Quote every image tag in your values so YAML does not turn a number-like tag into a number. The backend images (`api`, `events`, `file-server`, `proxy`, `pushd`, `crond`, `gifbox` and `voice-ingress`) share one version and should be updated together.

:::note

The Stoat backend images run as the `nonroot` user, so the chart sets the default container user to `65532`. The web container runs with its own start command instead of `npm start`, so it can work without write access to its own directory. If you change the web image, check that its start script has not changed.

:::

## First Start

1. Open the app at the first hostname you configured and register with one of your invite codes.
2. Create a chat server.
3. Send a message, upload an image, and join a voice channel to confirm the real-time connection, the S3 storage and LiveKit all work.
