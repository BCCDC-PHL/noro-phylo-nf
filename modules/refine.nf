process refine {

    tag { params.run_name }

    publishDir "${params.outdir}/tree/", pattern: "*{nwk,json}", mode: 'copy'

    input:
    path(tree)
    path(alignment)
    path(metadata)

    output:
    path("tree_refine.nwk"), emit: tree
    path("node_data_refine.json"), emit: node_data
    path("refine_provenance.yml"), emit: provenance

    script:
    time_tree = params.time_tree ? "--timetree" : ""
    root_value = params.root_name ? "--root ${params.root_name}" : "--keep-root"
    """
    printf -- "- process_name: ${task.process}\\n" >> refine_provenance.yml
    printf -- "  tools:\\n"                         >> refine_provenance.yml
    printf -- "    - tool_name: augur\\n"           >> refine_provenance.yml
    printf -- "      tool_version: \$(augur --version 2>&1 | cut -d' ' -f2)\\n" >> refine_provenance.yml
    printf -- "      parameters:\\n"                >> refine_provenance.yml
    printf -- "        - parameter: time_tree\\n"   >> refine_provenance.yml
    printf -- "          value: ${params.time_tree}\\n" >> refine_provenance.yml
    printf -- "        - parameter: root\\n"        >> refine_provenance.yml
    printf -- "          value: ${params.root_name}\\n" >> refine_provenance.yml
    printf -- "        - parameter: divergence_units\\n" >> refine_provenance.yml
    printf -- "          value: ${params.divergence_units}\\n" >> refine_provenance.yml

    augur refine \
        --tree ${tree} \
        --alignment ${alignment} \
        --metadata ${metadata} \
        ${time_tree} \
        ${root_value} \
        --divergence-units ${params.divergence_units} \
        --output-tree tree_refine.nwk \
        --output-node-data node_data_refine.json
    """
}
