#!/usr/bin/env python3
"""Build an Augur metadata table from noro-typing-nf FASTA headers.

Headers are accession|type|...; the type field holds a genotype, a P-type or both
joined by - or _ (GII.4, GII.P16, GII.4-GII.P16). Consensus sequences from
noro-typing-nf end in |composite, or |global with four fields, and are marked as samples.
"""
import argparse
import csv
import os
import re
import sys
from datetime import date

from Bio import SeqIO

COLUMNS = ['strain', 'accession', 'genotype', 'ptype', 'sequence_type', 'date']


def parse_header(header: str, delim: str = '|') -> dict:
    """Return one metadata row for a FASTA header."""
    fields = header.split(delim)
    types = re.split(r'[-_]', fields[1]) if len(fields) > 1 else []
    is_sample = fields[-1] == 'composite' or (fields[-1] == 'global' and len(fields) == 4)
    return {
        'strain': header,
        'accession': fields[0],
        'genotype': next((t for t in types if t and '.P' not in t), ''),
        'ptype': next((t for t in types if '.P' in t), ''),
        'sequence_type': 'sample' if is_sample else 'reference',
        'date': '',
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('fasta', nargs='+', help='Sequences to build metadata for, including the alignment reference')
    parser.add_argument('-o', '--output', required=True, help='Output metadata TSV')
    parser.add_argument('--fetch-dates', action='store_true',
                        help='Look up reference collection dates in GenBank; samples get today\'s date')
    args = parser.parse_args()

    # The reference may also be among the input sequences; keep one row per strain
    headers = dict.fromkeys(record.id for path in args.fasta for record in SeqIO.parse(path, 'fasta'))
    rows = [parse_header(header) for header in headers]

    if args.fetch_dates:
        if not os.environ.get('NCBI_EMAIL'):
            sys.exit('ERROR: --fetch-dates needs the NCBI_EMAIL environment variable.')
        from get_dates import parse_dates
        accessions = sorted({r['accession'].split('.')[0] for r in rows if r['sequence_type'] == 'reference'})
        dates = parse_dates(accessions) if accessions else {}
        today = date.today().isoformat()
        for r in rows:
            r['date'] = today if r['sequence_type'] == 'sample' else dates.get(r['accession'].split('.')[0], '')

    with open(args.output, 'w', newline='') as outfile:
        writer = csv.DictWriter(outfile, fieldnames=COLUMNS, delimiter='\t', lineterminator='\n')
        writer.writeheader()
        writer.writerows(rows)


if __name__ == '__main__':
    main()
