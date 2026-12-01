process tree {

    tag { params.run_name }

    publishDir "${params.outdir}/tree/", pattern: "tree_base.nwk", mode: 'copy'

    input:
    path(alignment)

    output:
    path("tree_base.nwk"), emit: tree
    path("tree_provenance.yml"), emit: provenance

    script:
    """
    printf -- "- process_name: ${task.process}\\n" >> tree_provenance.yml
    printf -- "  tools:\\n"                         >> tree_provenance.yml
    printf -- "    - tool_name: augur\\n"           >> tree_provenance.yml
    printf -- "      tool_version: \$(augur --version 2>&1 | cut -d' ' -f2)\\n" >> tree_provenance.yml
    printf -- "      parameters:\\n"                >> tree_provenance.yml
    printf -- "        - parameter: method\\n"      >> tree_provenance.yml
    printf -- "          value: ${params.tree_method}\\n" >> tree_provenance.yml
    if [ "${params.tree_method}" == "iqtree" ]; then
        printf -- "    - tool_name: iqtree\\n"      >> tree_provenance.yml
        printf -- "      tool_version: \$(iqtree2 --version | grep -o -m1 'version [0-9.]*' | cut -d' ' -f2)\\n" >> tree_provenance.yml
    fi

    augur tree \
        --nthreads ${task.cpus} \
        --alignment ${alignment} \
        --method ${params.tree_method} \
        --output tree_base.nwk
    """
}
