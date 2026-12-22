{{- define "stoat.configmaps" -}}
  {{- $url := .Values.chartContext.appUrl | trimSuffix "/" -}}
  {{- $host := $url | trimPrefix "https://" | trimPrefix "http://" }}
web:
  enabled: true
  data:
    REVOLT_PUBLIC_URL: {{ $url | quote }}
    VITE_HOST: {{ $host | quote }}
    VITE_API_URL: {{ printf "%s/api" $url | quote }}
    {{- /* VITE_DEV_WS_URL, VITE_DEV_MEDIA_URL and VITE_DEV_PROXY_URL are deliberately not set:
    they override the endpoints from the API root response and break first login after sign-up. */}}
    {{- if .Values.stoat.secrets.tenorKey }}
    VITE_DEV_GIFBOX_URL: {{ printf "%s/gifbox" $url | quote }}
    {{- end }}
    VITE_CFG_ENABLE_VIDEO: {{ .Values.stoat.voice.enabled | quote }}
{{- end -}}