process concat_sequences {

    tag { params.run_name }

    executor 'local'

    publishDir "${params.outdir}/align/", mode: 'copy'

    input:
    path(fasta_files)

    output:
    path("concatenated.fasta")

    script:
    """
    cat ${fasta_files} > concatenated.fasta
    """
}

process align {

    tag { params.run_name }

    publishDir "${params.outdir}/align/", pattern: "alignment.fasta", mode: 'copy'

    input:
    path(multifasta)
    path(reference)

    output:
    path("alignment.fasta"), emit: alignment
    path("align_provenance.yml"), emit: provenance

    script:
    """
    printf -- "- process_name: ${task.process}\\n" >> align_provenance.yml
    printf -- "  tools:\\n"                         >> align_provenance.yml
    printf -- "    - tool_name: augur\\n"           >> align_provenance.yml
    printf -- "      tool_version: \$(augur --version 2>&1 | cut -d' ' -f2)\\n" >> align_provenance.yml
    printf -- "    - tool_name: mafft\\n"           >> align_provenance.yml
    printf -- "      tool_version: \$(mafft --version 2>&1 | cut -d' ' -f1 | sed 's/^v//')\\n" >> align_provenance.yml

    augur align \
        --sequences ${multifasta} \
        --reference-sequence ${reference} \
        --output alignment.fasta \
        --fill-gaps \
        --nthreads ${task.cpus}
    """
}
