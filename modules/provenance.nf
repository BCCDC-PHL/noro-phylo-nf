process pipeline_provenance {

    tag { pipeline_name + " / " + pipeline_version }

    executor 'local'

    input:
    tuple val(session_id), val(run_name), val(pipeline_name), val(pipeline_version), val(analysis_start_time)

    output:
    file("pipeline_provenance.yml")

    script:
    """
    printf -- "- pipeline_name: ${pipeline_name}\\n"                  >> pipeline_provenance.yml
    printf -- "  pipeline_version: ${pipeline_version}\\n"            >> pipeline_provenance.yml
    printf -- "  nextflow_session_id: ${session_id}\\n"               >> pipeline_provenance.yml
    printf -- "  nextflow_run_name: ${run_name}\\n"                   >> pipeline_provenance.yml
    printf -- "  timestamp_analysis_start: ${analysis_start_time}\\n" >> pipeline_provenance.yml
    """
}

process collect_provenance {

    tag { params.run_name }

    executor 'local'

    publishDir "${params.outdir}", pattern: "${params.run_name}_provenance.yml", mode: 'copy'

    input:
    path(provenance_files)

    output:
    path("${params.run_name}_provenance.yml")

    script:
    """
    cat pipeline_provenance.yml \$(ls *_provenance.yml | grep -v '^pipeline_provenance.yml\$' | sort) > ${params.run_name}_provenance.yml
    """
}
