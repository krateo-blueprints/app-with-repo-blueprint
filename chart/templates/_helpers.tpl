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
{{- fail "workload.size must be one of small, medium, large" -}}
{{- end -}}
{{- toYaml (get $sizes $size) -}}
{{- end -}}

{{- /* Which provider configuration authenticates the repository, and so with whose token. The platform decides it: for one namespace
       in krateo-system/project-binding-<namespace>, for all of them in krateo-system/cmp-project-binding-settings (keys
       githubConfiguration and githubConfigurationNamespace, default krateo-system; the namespace's own object wins). Both are read
       by name. repository.configurationRef stays at its default or repeats what the platform set; any other value stops the render.
       With neither key the default is used, and only the default. */ -}}
{{- define "app-with-repo.configurationRef" -}}
{{- $v := .Values.repository.configurationRef -}}
{{- $isDefault := and (eq $v.name "github-blueprints-config") (eq $v.namespace "krateo-system") -}}
{{- $b := lookup "v1" "ConfigMap" "krateo-system" (printf "project-binding-%s" .Release.Namespace) -}}
{{- $s := lookup "v1" "ConfigMap" "krateo-system" "cmp-project-binding-settings" -}}
{{- $name := "" -}}{{- $ns := "" -}}
{{- range $source := list $b $s -}}
{{- if and (not $name) $source $source.data -}}
{{- $name = get $source.data "githubConfiguration" | default "" | toString -}}
{{- $ns = get $source.data "githubConfigurationNamespace" | default "krateo-system" | toString -}}
{{- end -}}
{{- end -}}
{{- if $name -}}
{{- if and (not $isDefault) (or (ne $v.name $name) (ne $v.namespace $ns)) -}}{{- fail "repository.configurationRef names a provider configuration other than the one the platform set; remove it or leave the default" -}}{{- end -}}
{{- else -}}
{{- if not $isDefault -}}{{- fail "repository.configurationRef names a provider configuration the platform has not set; leave the default" -}}{{- end -}}
{{- $name = $v.name -}}{{- $ns = $v.namespace -}}
{{- end -}}
name: {{ $name | quote }}
namespace: {{ $ns | quote }}
{{- end -}}
