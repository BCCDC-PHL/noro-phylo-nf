#!/usr/bin/env nextflow

/*
 *   noro-phylo-nf
 *   -------------
 *   Align norovirus sequences to the GI reference, build and refine a tree with
 *   Augur, and export it with genotype and P-type annotations for Auspice.
 */

nextflow.enable.dsl = 2

include { concat_sequences }    from './modules/align.nf'
include { align }               from './modules/align.nf'
include { make_metadata }       from './modules/metadata.nf'
include { tree }                from './modules/tree.nf'
include { refine }              from './modules/refine.nf'
include { ancestral }           from './modules/ancestral.nf'
include { translate }           from './modules/translate.nf'
include { export }              from './modules/export.nf'
include { pipeline_provenance } from './modules/provenance.nf'
include { collect_provenance }  from './modules/provenance.nf'

log.info """
  Norovirus Phylogenetics Pipeline
  ===================================
  projectDir        : ${projectDir}
  launchDir         : ${launchDir}
  fasta_dir         : ${params.fasta_dir}
  sequences         : ${params.sequences}
  metadata          : ${params.metadata}
  reference         : ${params.reference}
  outdir            : ${params.outdir}
  pipeline run name : ${workflow.runName}
  pipeline version  : ${workflow.manifest.version}
  run_name          : ${params.run_name}
  user              : ${workflow.userName}
  Git repository    : ${workflow.repository}
  git commit id     : ${workflow.commitId}
  branch            : ${workflow.revision}
""".stripIndent()


workflow {

    if ((params.fasta_dir == 'NO_FILE') == (params.sequences == 'NO_FILE')) {
        error "ERROR: Give exactly one of '--fasta_dir' or '--sequences'."
    }
    if (!(params.reference_annotation =~ /.+\.(gff3?|gb|gbk)$/)) {
        error "ERROR: '--reference_annotation' must be a GFF or GenBank file."
    }
    if (params.fetch_dates && params.metadata == 'NO_FILE' && !System.getenv('NCBI_EMAIL')) {
        error "ERROR: '--fetch_dates' needs the NCBI_EMAIL environment variable set to your email address."
    }

    ch_workflow_metadata = Channel.value([
        workflow.sessionId,
        workflow.runName,
        workflow.manifest.name,
        workflow.manifest.version,
        workflow.start,
    ])

    ch_pipeline_provenance = pipeline_provenance(ch_workflow_metadata)

    ch_reference = Channel.fromPath(params.reference, checkIfExists: true).first()
    ch_reference_annotation = Channel.fromPath(params.reference_annotation, checkIfExists: true).first()
    ch_auspice_config = Channel.fromPath(params.auspice_config, checkIfExists: true).first()

    main:

    if (params.fasta_dir != 'NO_FILE') {
        ch_fasta_files = Channel.fromPath(params.fasta_search_paths)
            .ifEmpty{ error "ERROR: No FASTA files found under '${params.fasta_dir}'." }
        ch_multifasta = concat_sequences(ch_fasta_files.collect())
    } else {
        ch_multifasta = Channel.fromPath(params.sequences, checkIfExists: true)
    }

    if (params.metadata != 'NO_FILE') {
        ch_metadata = Channel.fromPath(params.metadata, checkIfExists: true).first()
        ch_metadata_provenance = Channel.empty()
    } else {
        make_metadata(ch_multifasta, ch_reference)
        ch_metadata = make_metadata.out.metadata
        ch_metadata_provenance = make_metadata.out.provenance
    }

    align(ch_multifasta, ch_reference)
    tree(align.out.alignment)
    refine(tree.out.tree, align.out.alignment, ch_metadata)
    ancestral(refine.out.tree, align.out.alignment)
    translate(refine.out.tree, ch_reference_annotation, ancestral.out.node_data)

    ch_node_data = refine.out.node_data
        .mix(ancestral.out.node_data)
        .mix(translate.out.node_data)
        .collect()

    export(refine.out.tree, ch_metadata, ch_node_data, ch_auspice_config)

    ch_provenance = ch_pipeline_provenance
        .mix(ch_metadata_provenance)
        .mix(align.out.provenance)
        .mix(tree.out.provenance)
        .mix(refine.out.provenance)
        .mix(ancestral.out.provenance)
        .mix(translate.out.provenance)
        .mix(export.out.provenance)
        .collect()

    collect_provenance(ch_provenance)
}
