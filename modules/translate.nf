process translate {

    tag { params.run_name }

    publishDir "${params.outdir}/translate/", pattern: "*.json", mode: 'copy'

    input:
    path(tree_refined)
    path(reference_annotation)
    path(node_data_ancestral)

    output:
    path("node_data_translate.json"), emit: node_data
    path("translate_provenance.yml"), emit: provenance

    script:
    """
    printf -- "- process_name: ${task.process}\\n" >> translate_provenance.yml
    printf -- "  tools:\\n"                         >> translate_provenance.yml
    printf -- "    - tool_name: augur\\n"           >> translate_provenance.yml
    printf -- "      tool_version: \$(augur --version 2>&1 | cut -d' ' -f2)\\n" >> translate_provenance.yml

    augur translate \
        --tree ${tree_refined} \
        --ancestral-sequences ${node_data_ancestral} \
        --reference-sequence ${reference_annotation} \
        --output-node-data node_data_translate.json
    """
}
