{{- define "stoat.configmaps" -}}
  {{- $url := .Values.chartContext.appUrl | trimSuffix "/" -}}
  {{- $host := $url | trimPrefix "https://" | trimPrefix "http://" }}
web:
  enabled: true
  data:
    REVOLT_PUBLIC_URL: {{ $url | quote }}
    VITE_HOST: {{ $host | quote }}
    VITE_API_URL: {{ printf "%s/api" $url | quote }}
    VITE_DEV_WS_URL: {{ printf "wss://%s/ws" $host | quote }}
    VITE_DEV_MEDIA_URL: {{ printf "%s/autumn" $url | quote }}
    VITE_DEV_PROXY_URL: {{ printf "%s/january" $url | quote }}
    VITE_DEV_GIFBOX_URL: {{ printf "%s/gifbox" $url | quote }}
    VITE_CFG_ENABLE_VIDEO: {{ .Values.stoat.voice.enabled | quote }}
{{- end -}}