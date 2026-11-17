process export {

    tag { params.run_name }

    publishDir "${params.outdir}/auspice/", pattern: "*.json", mode: 'copy'

    input:
    path(tree_refined)
    path(metadata)
    path(node_data)
    path(auspice_config)

    output:
    path("${params.run_name}.json"), emit: json
    path("export_provenance.yml"), emit: provenance

    script:
    """
    printf -- "- process_name: ${task.process}\\n" >> export_provenance.yml
    printf -- "  tools:\\n"                         >> export_provenance.yml
    printf -- "    - tool_name: augur\\n"           >> export_provenance.yml
    printf -- "      tool_version: \$(augur --version 2>&1 | cut -d' ' -f2)\\n" >> export_provenance.yml

    export AUGUR_RECURSION_LIMIT=${params.recursion_limit}

    augur export v2 \
        --tree ${tree_refined} \
        --metadata ${metadata} \
        --node-data ${node_data} \
        --auspice-config ${auspice_config} \
        --minify-json \
        --output ${params.run_name}.json
    """
}
