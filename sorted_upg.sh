#!/bin/sh
# Usage: ./sort_table_perl.sh input.html output.html
# Requires: perl

INPUT="/var/lib/jenkins/workspace/FORM_TO_EXCELV2/incident_data.html"
OUTPUT="/var/lib/jenkins/workspace/FINAL_SORT/SORTED_FINAL.html"
OUTPUT_MASTER="/var/lib/jenkins/workspace/FINAL_SORT/SORTED_MASTER.html"

perl -0777 -pe '
  # Work on whole file in $_ (slurp mode -0777)
  # Capture (prefix)(<table ...>)(table_body)(</table>)(suffix)
  if (m{^(.*?)(<table\b[^>]*>)(.*?)(</table>)(.*)$}is) {
    my ($pre, $topen, $tbody, $tclose, $post) = ($1, $2, $3, $4, $5);

    # Extract all <tr>...</tr> blocks (non-greedy, dot matches newline thanks to /s)
    my @trs = ($tbody =~ m{(<tr\b.*?</tr>)}igs);

    if (@trs) {
      # First row to keep as-is
      my $first = shift @trs;

      # Prepare array of [key,row] for sorting
      my @pairs;
      foreach my $r (@trs) {
        # Grab content of first <td>... </td>
        my ($k) = $r =~ m{<td\b[^>]*>(.*?)</td>}is;
        $k = "" unless defined $k;
        # remove any HTML tags inside the key and normalize whitespace
        $k =~ s/<[^>]*>//g;
        $k =~ s/^\s+|\s+$//g;
        push @pairs, [lc($k), $r];   # store lowercase key for case-insensitive sort
      }

      # stable sort by key (preserves relative order for equal keys)
      @pairs = sort { $a->[0] cmp $b->[0] } @pairs;

      # Rebuild tbody: keep first row then sorted rows
      my $new_body = $first . "\n";
      foreach my $p (@pairs) { $new_body .= $p->[1] . "\n"; }

      # Replace the original table body with the new body
      $_ = $pre . $topen . $new_body . $tclose . $post;
    } else {
      # no <tr> inside table — leave file unchanged
      $_ = $_;
    }
  }
' "$INPUT" \
| sed "s|</head>|<link rel=\"stylesheet\" href=\"background.css\"></head>|" \
> "$OUTPUT"
