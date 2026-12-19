{{- define "stoat.wait.rabbitmq" -}}
{{- $fullname := include "tc.v1.common.lib.chart.names.fullname" $ -}}
{{- $host := .Values.stoat.rabbitmq.external.host | default (printf "%s-rabbitmq" $fullname) -}}
enabled: true
type: init
imageSelector: ubuntuImage
command: /bin/bash
args:
  - -c
  - |
    until (echo > /dev/tcp/{{ $host }}/{{ .Values.stoat.rabbitmq.external.port }}) 2>/dev/null; do
      echo "Waiting for RabbitMQ at {{ $host }}..."
      sleep 3
    done
{{- end -}}