# noro-phylo-nf

![Pipeline Logo](./images/noro-phylo-nf-logo.png)

A Nextflow pipeline that builds an annotated norovirus phylogeny with the [Augur](https://docs.nextstrain.org/projects/augur/) toolkit and exports it for viewing in [Auspice](https://auspice.us). It is the companion to [noro-typing-nf](https://github.com/BCCDC-PHL/noro-typing-nf): give it the consensus sequences that pipeline produces, together with typed reference genomes, and it returns a tree coloured by genotype and P-type.

## Steps

```mermaid
graph TD
    A[FASTA directory or multi-FASTA] --> B[concatenate]
    B --> C[augur align, MAFFT]
    A2[GI reference] --> C
    B --> M[metadata from headers, optional GenBank dates]
    C --> D[augur tree, IQ-TREE]
    D --> E[augur refine]
    M --> E
    E --> F[augur ancestral]
    F --> G[augur translate]
    K[GI reference annotation] --> G
    E & F & G --> H[augur export v2]
    M --> H
```

Sequences are aligned to the GI.1 Norwalk reference (NC_001959.2), which is added to the alignment and used as the default root. The tree is built with IQ-TREE, refined, given reconstructed ancestral sequences and amino acid changes, and exported as one Auspice JSON file.

## Quick start

```bash
nextflow run BCCDC-PHL/noro-phylo-nf -r v0.2.0 \
    -profile conda \
    --fasta_dir /path/to/consensus_and_references \
    --outdir results
```

Drag `results/auspice/<run_name>.json` onto [auspice.us](https://auspice.us) to view the tree.

The pipeline is tested with Nextflow 24.10.

## Inputs

Give exactly one of:

- `--fasta_dir`: a directory searched recursively for `*.fa`, `*.fasta` and `*.fna` files, which are concatenated. The directory name is the run name.
- `--sequences`: one multi-FASTA file. Its name, without the extension, is the run name.

Set `--run_name` to override either.

### Metadata

Without `--metadata`, the pipeline builds a metadata table from the FASTA headers. Headers are read as `accession|type|...`, the format used by noro-typing-nf and its databases:

```
>M87661|GI.1|Norwalk_Virus                      reference, genotype GI.1
>MK073894|GII.P16|Hu/US/2016                    reference, P-type GII.P16
>S01|GII.4-GII.P16|KY-MK|composite              sample, GII.4 and GII.P16
>S02|GII.17-GII.P17|AB123|global                sample, from the global workflow
```

The type field may hold a genotype, a P-type, or both joined by `-` or `_`. Sequences whose header ends in `|composite`, or in `|global` with four fields, are noro-typing-nf consensus sequences and are marked as samples; everything else is marked as a reference. The table has columns `strain`, `accession`, `genotype`, `ptype`, `sequence_type` and `date`.

To supply your own table, pass `--metadata` with a tab-separated file whose `strain` column matches the FASTA headers. Any column named in `assets/auspice_config.json` becomes a colouring in Auspice.

### Dates and time trees

`--time_tree` fits a time-scaled tree with TreeTime, which needs a date for every sequence. Either give dates in `--metadata`, or set `--fetch_dates`. With `--fetch_dates`, collection dates for reference sequences are looked up in GenBank by accession; when a record has no collection date, the earliest submission date on the record is used instead. Samples are given the date of the run, so pass real sample dates in `--metadata` if they matter. `--fetch_dates` needs your email address in the `NCBI_EMAIL` environment variable and uses `NCBI_API_KEY` if it is set.

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `--fasta_dir` | | Directory of FASTA files |
| `--sequences` | | One multi-FASTA file, instead of `--fasta_dir` |
| `--outdir` | `results` | Output directory |
| `--run_name` | input name | Name of the Auspice JSON and run-level files |
| `--metadata` | built from headers | Tab-separated metadata with a `strain` column |
| `--fetch_dates` | `false` | Look up reference collection dates in GenBank |
| `--reference` | `assets/norovirus_g1_reference.fasta` | Alignment reference |
| `--reference_annotation` | `assets/norovirus_g1_reference.gff3` | GFF or GenBank annotation for amino acid translation |
| `--auspice_config` | `assets/auspice_config.json` | Auspice colourings, filters and panels |
| `--tree_method` | `iqtree` | `augur tree` method: `iqtree`, `fasttree` or `raxml` |
| `--time_tree` | `false` | Fit a time-scaled tree |
| `--divergence_units` | `mutations-per-site` | Branch length units, or `mutations` |
| `--root_name` | `NC_001959.2` | Sequence to root on; empty keeps the root `augur tree` chose |
| `--cache` | | Conda environment cache directory |

## Outputs

```
results/
├── auspice/<run_name>.json             tree and annotations for Auspice
├── align/
│   ├── concatenated.fasta              --fasta_dir only
│   └── alignment.fasta
├── metadata/metadata.tsv               when built from headers
├── tree/
│   ├── tree_base.nwk
│   ├── tree_refine.nwk
│   └── node_data_refine.json
├── ancestral/node_data_ancestral.json
├── translate/node_data_translate.json
├── <run_name>_provenance.yml
└── <run_name>_noro-phylo-nf_nextflow_{report,timeline}.html, ..._trace.txt
```

`<run_name>_provenance.yml` records the pipeline version, the Nextflow session, and the versions of Augur, MAFFT and IQ-TREE with the settings used at each step.

## Citation

Manuscript in preparation. Until then, cite this repository.

## License

MIT. See [LICENSE](LICENSE).
