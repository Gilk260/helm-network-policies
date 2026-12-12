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

{{/*
Selector of the pods a policy applies to: the rule's podSelector, or the whole
namespace without one. Rendered as the value of `spec.podSelector`.
*/}}
{{- define "netpol.podSelector" -}}
{{- if . -}}
{{- toYaml . | nindent 4 -}}
{{- else -}}
{{ " {}" }}
{{- end -}}
{{- end -}}

{{/*
Normalizes a ports or boolean option (fromTraefik, fromAllNamespaces, fromNodes,
internet, apiServer, allClusterEgress) into a YAML list of rules
{suffix, ports, protocol, podSelector}:
- legacy form (`[ports]` or `true`): one namespace-wide rule, suffix "";
- map form (`{<key>: {ports, protocol, podSelector}}`): one rule per key, suffix "-<key>".
In the map form, a rule without ports opens every port of every protocol.
*/}}
{{- define "netpol.rules" -}}
{{- $out := list -}}
{{- if kindIs "map" . -}}
{{- range $key, $rule := . -}}
{{- $out = append $out (merge (dict "suffix" (printf "-%s" $key)) ($rule | default dict)) -}}
{{- end -}}
{{- else if kindIs "bool" . -}}
{{- if . }}{{ $out = append $out (dict "suffix" "") }}{{ end -}}
{{- else if . -}}
{{- $out = append $out (dict "suffix" "" "ports" .) -}}
{{- end -}}
{{- toYaml $out -}}
{{- end -}}

{{/*
Name of a policy for a list item ({namespace|cidrs, ports, podSelector}): pod-scoped
items get their index appended, so several selectors on one peer cannot collide.
Takes (list base index item).
*/}}
{{- define "netpol.itemName" -}}
{{- $base := index . 0 -}}
{{- $item := index . 2 -}}
{{- if $item.podSelector -}}
{{- printf "%s-%v" $base (index . 1) -}}
{{- else -}}
{{- $base -}}
{{- end -}}
{{- end -}}
