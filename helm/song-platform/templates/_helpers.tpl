{{- define "song-platform.labels" }}
  labels:
    date: {{ now | htmlDate }}
    version: {{ $.Chart.Version }}
{{- end }}
