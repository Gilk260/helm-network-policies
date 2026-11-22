{{- define "netpol.cidrs" -}}
{{- $root := index . 0 -}}
{{- $cidrs := index . 1 -}}
{{- if eq (kindOf $cidrs) "string" -}}
{{- $cidrs = index $root.Values $cidrs -}}
{{- end -}}
{{- toYaml $cidrs -}}
{{- end -}}

{{- define "netpol.ports" -}}
{{- $protocol := "TCP" -}}
{{- if gt (len .) 1 }}{{ $protocol = index . 1 | default "TCP" }}{{ end -}}
{{- range index . 0 }}
- protocol: {{ $protocol }}
  port: {{ . }}
{{- end }}
{{- end -}}

{{- define "netpol.nsSelector" -}}
namespaceSelector:
  matchLabels:
    kubernetes.io/metadata.name: {{ . }}
{{- end -}}
