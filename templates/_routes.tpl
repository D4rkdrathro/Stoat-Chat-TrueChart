{{- define "stoat.routes.voice" -}}
rules:
  - name: livekit
    matches:
      - path:
          type: PathPrefix
          value: /livekit
    backendRefs:
      - targetSelector: livekit
        port: 7880
    filters:
      - type: URLRewrite
        urlRewrite:
          path:
            type: ReplacePrefixMatch
            replacePrefixMatch: /
    timeouts:
      request: 3600s
      backendRequest: 3600s
  - name: ingress
    matches:
      - path:
          type: PathPrefix
          value: /ingress
    backendRefs:
      - targetSelector: voice
        port: 8500
    filters:
      - type: URLRewrite
        urlRewrite:
          path:
            type: ReplacePrefixMatch
            replacePrefixMatch: /
    timeouts:
      request: 3600s
      backendRequest: 3600s
{{- end -}}