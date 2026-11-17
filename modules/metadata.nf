process make_metadata {

    tag { params.run_name }

    // Local so --fetch_dates can reach NCBI from the head node
    executor 'local'

    publishDir "${params.outdir}/metadata/", pattern: "metadata.tsv", mode: 'copy'

    input:
    path(multifasta)
    path(reference)

    output:
    path("metadata.tsv"), emit: metadata
    path("metadata_provenance.yml"), emit: provenance

    script:
    fetch_dates = params.fetch_dates ? '--fetch-dates' : ''
    """
    printf -- "- process_name: ${task.process}\\n"   >> metadata_provenance.yml
    printf -- "  parameters:\\n"                      >> metadata_provenance.yml
    printf -- "    - parameter: fetch_dates\\n"       >> metadata_provenance.yml
    printf -- "      value: ${params.fetch_dates}\\n" >> metadata_provenance.yml

    make_metadata.py ${multifasta} ${reference} ${fetch_dates} --output metadata.tsv
    """
}
