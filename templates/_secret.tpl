{{- define "stoat.secrets" -}}
  {{- $fullname := include "tc.v1.common.lib.chart.names.fullname" $ -}}
  {{- $url := .Values.chartContext.appUrl | trimSuffix "/" -}}
  {{- $host := $url | trimPrefix "https://" | trimPrefix "http://" -}}
  {{- $mongo := .Values.dependencies.mongodb.depconfig.creds -}}
  {{- $redis := .Values.dependencies.valkey.depconfig.creds -}}
  {{- $s3 := .Values.stoat.s3 }}
config:
  enabled: true
  data:
    Revolt.toml: |
      production = true

      [database]
      mongodb = {{ $mongo.complete | trimAll "\"" | quote }}
      redis = {{ $redis.url | trimAll "\"" | quote }}

      [rabbit]
      host = {{ .Values.stoat.rabbitmq.external.host | default (printf "%s-rabbitmq" $fullname) | quote }}
      port = {{ .Values.stoat.rabbitmq.external.port }}
      username = {{ .Values.stoat.rabbitmq.username | quote }}
      password = {{ .Values.stoat.secrets.rabbitmqPassword | quote }}

      [hosts]
      app = {{ $url | quote }}
      api = {{ printf "%s/api" $url | quote }}
      events = {{ printf "wss://%s/ws" $host | quote }}
      autumn = {{ printf "%s/autumn" $url | quote }}
      january = {{ printf "%s/january" $url | quote }}

      [files]
      encryption_key = {{ .Values.stoat.secrets.encryptionKey | quote }}

      [pushd.vapid]
      private_key = {{ .Values.stoat.secrets.vapidPrivateKey | quote }}
      public_key = {{ .Values.stoat.secrets.vapidPublicKey | quote }}

      {{- if .Values.stoat.secrets.tenorKey }}
      [api.security]
      tenor_key = {{ .Values.stoat.secrets.tenorKey | quote }}
      {{- end }}

      {{- if .Values.stoat.voice.enabled }}

      [api.livekit.nodes.worldwide]
      url = "http://{{ $fullname }}-livekit:7880"
      lat = 0.0
      lon = 0.0
      key = {{ .Values.stoat.secrets.livekitKey | quote }}
      secret = {{ .Values.stoat.secrets.livekitSecret | quote }}

      [hosts.livekit]
      worldwide = {{ printf "wss://%s/livekit" $host | quote }}
      {{- end }}

      {{- with .Values.stoat.smtp }}
      {{- if .host }}

      [api.smtp]
      host = {{ .host | quote }}
      {{- with .port }}
      port = {{ . | int }}
      {{- end }}
      username = {{ .username | quote }}
      password = {{ .password | quote }}
      from_address = {{ .from | quote }}
      {{- with .replyTo }}
      reply_to = {{ . | quote }}
      {{- end }}
      {{- if not (kindIs "invalid" .useTLS) }}
      use_tls = {{ .useTLS }}
      {{- end }}
      {{- end }}
      {{- end }}

      [files.s3]
      endpoint = {{ $s3.endpoint | quote }}
      region = {{ $s3.region | quote }}
      default_bucket = {{ $s3.bucket | quote }}
      access_key_id = {{ $s3.accessKey | quote }}
      secret_access_key = {{ $s3.secretKey | quote }}
      path_style_buckets = {{ $s3.pathStyle }}

      [api.registration]
      invite_only = {{ .Values.stoat.registration.inviteOnly }}

      {{- if .Values.stoat.captcha.sitekey }}

      [api.security.captcha]
      hcaptcha_key = {{ .Values.stoat.captcha.secretKey | quote }}
      hcaptcha_sitekey = {{ .Values.stoat.captcha.sitekey | quote }}
      {{- end }}
            
      {{- if .Values.stoat.extraConfig }}
      {{ .Values.stoat.extraConfig | trim | nindent 6 }}
      {{- end }}
    livekit.yml: |
      rtc:
        use_external_ip: true
        port_range_start: {{ .Values.stoat.voice.udpPortStart }}
        port_range_end: {{ .Values.stoat.voice.udpPortEnd }}
        tcp_port: 7881
      redis:
        address: {{ $redis.plainporthost | trimAll "\"" | quote }}
        password: {{ index $redis "valkey-password" | trimAll "\"" | quote }}
      turn:
        enabled: false
      keys:
        {{ .Values.stoat.secrets.livekitKey | quote }}: {{ .Values.stoat.secrets.livekitSecret | quote }}
      webhook:
        api_key: {{ .Values.stoat.secrets.livekitKey | quote }}
        urls:
          - "http://{{ $fullname }}-voice:8500/worldwide"
{{- if not .Values.stoat.rabbitmq.external.host }}
rabbitmq:
  enabled: true
  data:
    RABBITMQ_DEFAULT_USER: {{ .Values.stoat.rabbitmq.username | quote }}
    RABBITMQ_DEFAULT_PASS: {{ .Values.stoat.secrets.rabbitmqPassword | quote }}
{{- end }}
{{- if .Values.stoat.registration.inviteCodes }}
invites:
  enabled: true
  data:
    MONGO_URI: {{ $mongo.complete | trimAll "\"" | quote }}
    INVITE_CODES: {{ join "," .Values.stoat.registration.inviteCodes | quote }}
{{- end }}
{{- end -}}