import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'bin'))
from make_metadata import parse_header


class TestParseHeader(unittest.TestCase):

    def test_reference_with_genotype_only(self):
        row = parse_header('M87661|GI.1|Norwalk_Virus')
        self.assertEqual((row['accession'], row['genotype'], row['ptype'], row['sequence_type']),
                         ('M87661', 'GI.1', '', 'reference'))

    def test_reference_with_ptype_only(self):
        row = parse_header('MK073894|GII.P16|strain')
        self.assertEqual((row['genotype'], row['ptype']), ('', 'GII.P16'))

    def test_composite_consensus_is_a_sample(self):
        row = parse_header('S01|GII.4-GII.P16|KY1-MK2|composite')
        self.assertEqual((row['accession'], row['genotype'], row['ptype'], row['sequence_type']),
                         ('S01', 'GII.4', 'GII.P16', 'sample'))

    def test_global_consensus_is_a_sample_but_global_reference_is_not(self):
        self.assertEqual(parse_header('S02|GII.17_GII.P17|AB123|global')['sequence_type'], 'sample')
        self.assertEqual(parse_header('AB123|GII.17_GII.P17|global')['sequence_type'], 'reference')

    def test_bare_accession(self):
        row = parse_header('NC_001959.2')
        self.assertEqual((row['accession'], row['genotype'], row['ptype']), ('NC_001959.2', '', ''))


if __name__ == '__main__':
    unittest.main()
