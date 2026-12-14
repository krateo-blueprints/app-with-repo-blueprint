{{- define "app-with-repo.name" -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "app-with-repo.labels" -}}
app.kubernetes.io/name: app-with-repo
app.kubernetes.io/instance: {{ .Release.Name | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end -}}

{{- define "app-with-repo.selectorLabels" -}}
app.kubernetes.io/name: app-with-repo
app.kubernetes.io/instance: {{ .Release.Name | quote }}
{{- end -}}

{{- /* The three sizes. The schema's enum is the gate; an unknown size fails the render rather than falling back to one. */ -}}
{{- define "app-with-repo.resources" -}}
{{- $sizes := dict
      "small"  (dict "requests" (dict "cpu" "25m"  "memory" "32Mi")  "limits" (dict "cpu" "100m" "memory" "64Mi"))
      "medium" (dict "requests" (dict "cpu" "100m" "memory" "64Mi")  "limits" (dict "cpu" "250m" "memory" "128Mi"))
      "large"  (dict "requests" (dict "cpu" "250m" "memory" "128Mi") "limits" (dict "cpu" "500m" "memory" "256Mi")) -}}
{{- $size := .Values.workload.size -}}
{{- if not (hasKey $sizes $size) -}}
{{- fail (printf "workload.size must be small, medium or large, got %q" $size) -}}
{{- end -}}
{{- toYaml (get $sizes $size) -}}
{{- end -}}
