{{- define "stoat.validation" -}}
    {{- /*S3 is required for file uploads to function. Technically everything else continues to work
        without it, but that's a pretty big feature to leave out so we try to enforce it here*/}}
    {{- $s3 := .Values.stoat.s3 -}} 
    {{- $_ := required "stoat.s3.endpoint is required (S3 is not bundled)" .Values.stoat.s3.endpoint -}}
    {{- $_ := required "stoat.s3.region is required" .Values.stoat.s3.region -}}
    {{- $_ := required "stoat.s3.bucket is required" .Values.stoat.s3.bucket -}}
    {{- $_ := required "stoat.s3.accessKey is required" .Values.stoat.s3.accessKey -}}
    {{- $_ := required "stoat.s3.secretKey is required" .Values.stoat.s3.secretKey -}}
    {{- $_ := required "stoat.secrets.encryptionKey is required (openssl rand -base64 32)" .Values.stoat.secrets.encryptionKey -}}
    {{- $_ := required "stoat.secrets.vapidPrivateKey is required" .Values.stoat.secrets.vapidPrivateKey -}}
    {{- $_ := required "stoat.secrets.vapidPublicKey is required" .Values.stoat.secrets.vapidPublicKey -}}
    {{- if .Values.stoat.voice.enabled -}}
        {{- $_ := required "stoat.secrets.livekitKey is required when voice is enabled (openssl rand -hex 6)" .Values.stoat.secrets.livekitKey -}}
        {{- $_ := required "stoat.secrets.livekitSecret is required when voice is enabled (openssl rand -hex 24)" .Values.stoat.secrets.livekitSecret -}}
    {{- end -}}
    {{- if .Values.stoat.smtp.host -}}
        {{- $_ := required "stoat.smtp.username is required when stoat.smtp.host is set" .Values.stoat.smtp.username -}}
        {{- $_ := required "stoat.smtp.password is required when stoat.smtp.host is set" .Values.stoat.smtp.password -}}
        {{- $_ := required "stoat.smtp.from is required when stoat.smtp.host is set" .Values.stoat.smtp.from -}}
    {{- end -}}
    {{- if or .Values.stoat.captcha.sitekey .Values.stoat.captcha.secretKey -}}
        {{- $_ := required "stoat.captcha.sitekey is required when a captcha secret key is set" .Values.stoat.captcha.sitekey -}}
        {{- $_ := required "stoat.captcha.secretKey is required when a captcha sitekey is set" .Values.stoat.captcha.secretKey -}}
    {{- end -}}
{{- end -}}