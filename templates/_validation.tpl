{{- define "stoat.validation" -}}
    {{- /*S3 is required for file uploads to function. Technically everything else continues to work
        without it, but that's a pretty big feature to leave out so we try to enforce it here*/ -}}
    {{- $s3 := .Values.stoat.s3 -}} 
    {{- $_ := required "stoat.s3.endpoint is required (S3 is not bundled)" .Values.stoat.s3.endpoint -}}
    {{- $_ := required "stoat.s3.region is required" .Values.stoat.s3.region -}}
    {{- $_ := required "stoat.s3.bucket is required" .Values.stoat.s3.bucket -}}
    {{- $_ := required "stoat.s3.accessKey is required" .Values.stoat.s3.accessKey -}}
    {{- $_ := required "stoat.s3.secretKey is required" .Values.stoat.s3.secretKey -}}
    {{- if .Values.stoat.smtp.host -}}
        {{- $_ := required "stoat.smtp.username is required when stoat.smtp.host is set" .Values.stoat.smtp.username -}}
        {{- $_ := required "stoat.smtp.password is required when stoat.smtp.host is set" .Values.stoat.smtp.password -}}
        {{- $_ := required "stoat.smtp.from is required when stoat.smtp.host is set" .Values.stoat.smtp.from -}}
    {{- end -}}
{{- end -}}