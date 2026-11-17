process ancestral {

    tag { params.run_name }

    publishDir "${params.outdir}/ancestral/", pattern: "*.json", mode: 'copy'

    input:
    path(tree_refined)
    path(alignment)

    output:
    path("node_data_ancestral.json"), emit: node_data
    path("ancestral_provenance.yml"), emit: provenance

    script:
    """
    printf -- "- process_name: ${task.process}\\n" >> ancestral_provenance.yml
    printf -- "  tools:\\n"                         >> ancestral_provenance.yml
    printf -- "    - tool_name: augur\\n"           >> ancestral_provenance.yml
    printf -- "      tool_version: \$(augur --version 2>&1 | cut -d' ' -f2)\\n" >> ancestral_provenance.yml

    augur ancestral \
        --tree ${tree_refined} \
        --alignment ${alignment} \
        --output-node-data node_data_ancestral.json \
        --keep-overhangs \
        --keep-ambiguous
    """
}
