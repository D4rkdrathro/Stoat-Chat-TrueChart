{{- define "stoat.validation" -}}
    {{- $s3 := .Values.stoat.s3 -}}
    {{- $secrets := .Values.stoat.secrets -}}
    {{- /*S3 is required for file uploads to function. Technically everything else continues to work
        without it, but that's a pretty big feature to leave out so we try to enforce it here*/}} 
    {{- $_ := required "stoat.s3.endpoint is required (S3 is not bundled)" $s3.endpoint -}}
    {{- $_ := required "stoat.s3.region is required" $s3.region -}}
    {{- $_ := required "stoat.s3.bucket is required" $s3.bucket -}}
    {{- $_ := required "stoat.s3.accessKey is required" $s3.accessKey -}}
    {{- $_ := required "stoat.s3.secretKey is required" $s3.secretKey -}}
    {{- /* Every secret must be set. gifboxApiKey is optional and is not listed. */ -}}
    {{- range $k := (list "vapidPrivateKey" "vapidPublicKey" "encryptionKey" "livekitKey" "livekitSecret" "rabbitmqPassword") -}}
        {{- $_ := required (printf "stoat.secrets.%s is required" $k) (get $secrets $k) -}}
    {{- end -}}

    {{- /* These run with publicly known credentials if left at the default, without any
        start-up error, so refuse to render instead. */ -}}
    {{- range $k := (list "livekitKey" "livekitSecret" "rabbitmqPassword") -}}
        {{- if eq (get $secrets $k) "PLACEHOLDER" -}}
            {{- fail (printf "stoat.secrets.%s must be changed from PLACEHOLDER" $k) -}}
        {{- end -}}
    {{- end -}}
    {{- if .Values.stoat.smtp.host -}}
        {{- $_ := required "stoat.smtp.username is required when stoat.smtp.host is set" .Values.stoat.smtp.username -}}
        {{- $_ := required "stoat.smtp.password is required when stoat.smtp.host is set" .Values.stoat.smtp.password -}}
        {{- $_ := required "stoat.smtp.from is required when stoat.smtp.host is set" .Values.stoat.smtp.from -}}
    {{- end -}}
    {{- range $k := (list "vapidPrivateKey" "vapidPublicKey" "encryptionKey" "livekitKey" "livekitSecret" "rabbitmqPassword") -}}
        {{- $_ := required (printf "stoat.secrets.%s is required" $k) (get $.Values.stoat.secrets $k) -}}
    {{- end -}}
{{- end -}}