# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{
  lib,
  md,
  render,
  renderWith,
}:

lib.debug.runTests {

  testHConstructsHeading = {
    expr = md.h 2 "Hosts";
    expected = {
      type = "heading";
      level = 2;
      text = "Hosts";
    };
  };

  testPConstructsParagraphFromString = {
    expr = md.p "One per machine.";
    expected = {
      type = "paragraph";
      text = "One per machine.";
    };
  };

  # sembr's actual shape is one clause per line — a list of lines reads
  # like the prose itself, no "\n" escapes and no ''-indentation
  # bookkeeping.
  testPConstructsParagraphFromLines = {
    expr = md.p [
      "First sentence here."
      "Second sentence, broken at the comma,"
      "follows after."
    ];
    expected = {
      type = "paragraph";
      text = "First sentence here.\nSecond sentence, broken at the comma,\nfollows after.";
    };
  };

  # A ''...'' multiline literal already gives real embedded newlines with
  # no "\n" escapes and no list brackets — p accepts it directly as a
  # plain string. Leading/trailing whitespace (from where the author
  # placed the opening/closing '') is trimmed automatically, so there's
  # no need to hand-glue the closing '' to the last line to avoid a
  # trailing newline.
  testPTrimsMultilineStringLiteral = {
    expr = md.p ''
      First sentence here.
      Second sentence, broken at the comma,
      follows after.
    '';
    expected = {
      type = "paragraph";
      text = "First sentence here.\nSecond sentence, broken at the comma,\nfollows after.";
    };
  };

  # A ''...'' literal ends up as the exact same `text` string (embedded
  # "\n", no different from typing "\n" by hand) once p builds the
  # block, so lineLength's sembr-preservation applies identically: it
  # never touches text that already has a line break in it, regardless
  # of how that break was authored.
  testMultilineStringLiteralPreservedByLineLength = {
    expr = renderWith { lineLength = 10; } [
      (md.p ''
        short
        this one is much too long to fit
      '')
    ];
    expected = ''
      short
      this one is much too long to fit'';
  };

  # flow is the escape hatch when a multiline literal is just convenient
  # authoring, not sembr: it collapses embedded line breaks into spaces
  # first, so the result has no "\n" left for lineLength to treat as an
  # authored break, and normal reflow applies.
  testFlowCollapsesLinesToSpaces = {
    expr = md.flow ''
      one
      two
      three
    '';
    expected = "one two three";
  };

  # The original authoring had 4 lines; wrapping at a different width
  # produces different line breaks, proving real reflow happened rather
  # than the original lines just being preserved.
  testFlowedTextGetsWrapped = {
    expr = renderWith { lineLength = 7; } [
      (md.p (
        md.flow ''
          one
          two
          three
          four
        ''
      ))
    ];
    expected = ''
      one two
      three
      four'';
  };

  # render.nix already treats lang as optional (`lang ? ""`), so code
  # itself doesn't need one — no more forcing a placeholder `code ""`
  # call for the common no-language case.
  testCodeConstructsCodeBlockNoLang = {
    expr = md.code "nh os switch -f ./system.nix";
    expected = {
      type = "code";
      text = "nh os switch -f ./system.nix";
    };
  };

  # Same as p/fn: a list of lines sidesteps ''-string indentation
  # bookkeeping entirely, each line just carries its own leading
  # whitespace explicitly.
  testCodeAcceptsLines = {
    expr = md.code [
      "let"
      "  mdnix = import ./.;"
      "in"
      "mdnix.lib.render [ ]"
    ];
    expected = {
      type = "code";
      text = "let\n  mdnix = import ./.;\nin\nmdnix.lib.render [ ]";
    };
  };

  # lang attaches the language the same way kids/refs attach children/
  # footnote — a named combinator instead of a positional argument that
  # would need an empty-string placeholder for the common no-lang case.
  testLangAttachesLanguage = {
    expr = md.lang "bash" (md.code "nh os switch -f ./system.nix");
    expected = {
      type = "code";
      lang = "bash";
      text = "nh os switch -f ./system.nix";
    };
  };

  testFnConstructsFootnote = {
    expr = md.fn "naming" "Hostnames match room labels.";
    expected = {
      type = "footnote";
      id = "naming";
      text = "Hostnames match room labels.";
    };
  };

  # fn's content is text-or-fragments, same as h/p.
  testFnConstructsFootnoteFromFragments = {
    expr = md.fn "a" [
      (md.text "See ")
      (md.ln "nixtamal" "https://nixtamal.toast.al/")
      (md.text ".")
    ];
    expected = {
      type = "footnote";
      id = "a";
      children = [
        (md.text "See ")
        (md.ln "nixtamal" "https://nixtamal.toast.al/")
        (md.text ".")
      ];
    };
  };

  testFnAcceptsLines = {
    expr = md.fn "a" [
      "First."
      "Second."
    ];
    expected = {
      type = "footnote";
      id = "a";
      text = "First.\nSecond.";
    };
  };

  testTextConstructsFragment = {
    expr = md.text "One per machine.";
    expected = {
      type = "text";
      text = "One per machine.";
    };
  };

  testFnrefConstructsFootnoteRefFragment = {
    expr = md.fnref "naming";
    expected = {
      type = "footnoteRef";
      id = "naming";
    };
  };

  testLnConstructsFragment = {
    expr = md.ln "nixtamal" "https://nixtamal.toast.al/";
    expected = {
      type = "link";
      text = "nixtamal";
      url = "https://nixtamal.toast.al/";
    };
  };

  testKidsAttachesChildren = {
    expr = md.kids [ (md.p "One per machine.") ] (md.h 2 "Hosts");
    expected = {
      type = "heading";
      level = 2;
      text = "Hosts";
      children = [ (md.p "One per machine.") ];
    };
  };

  testRefsAttachesFootnoteIds = {
    expr = md.refs [ "naming" ] (md.h 2 "Hosts");
    expected = {
      type = "heading";
      level = 2;
      text = "Hosts";
      footnote = [ "naming" ];
    };
  };

  # kids/refs compose by ordinary function application, no merge operator
  # visible at the call site.
  testKidsAndRefsCompose = {
    expr = render [
      (md.kids [ (md.p "One per machine.") ] (md.refs [ "naming" ] (md.h 2 "Hosts")))
      (md.fn "naming" "Hostnames match room labels.")
    ];
    expected = ''
      ## Hosts[^naming]

      One per machine.

      [^naming]: Hostnames match room labels.'';
  };

  # p auto-detects: a list of strings is sembr lines (joined with "\n"
  # into `text`); a list containing fragment attrsets becomes `children`
  # instead, same as the old dedicated pf constructor.
  testPConstructsParagraphFromFragments = {
    expr = md.p [
      (md.text "One per machine.")
      (md.fnref "naming")
      (md.text " See below.")
    ];
    expected = {
      type = "paragraph";
      children = [
        (md.text "One per machine.")
        (md.fnref "naming")
        (md.text " See below.")
      ];
    };
  };

  testConstructorsComposeFragments = {
    expr = render [
      (md.p [
        (md.text "One per machine.")
        (md.fnref "naming")
        (md.text " See below.")
      ])
      (md.fn "naming" "Hostnames match room labels.")
    ];
    expected = ''
      One per machine.[^naming] See below.

      [^naming]: Hostnames match room labels.'';
  };

  # h gets the same fragment-list detection as p: a footnote ref or link
  # can land inside heading text, at an exact point, the same way.
  testHConstructsHeadingFromFragments = {
    expr = md.h 2 [
      (md.text "Hosts")
      (md.fnref "naming")
    ];
    expected = {
      type = "heading";
      level = 2;
      children = [
        (md.text "Hosts")
        (md.fnref "naming")
      ];
    };
  };

  testHeadingConstructorComposesFragments = {
    expr = render [
      (md.h 1 [
        (md.text "Hosts")
        (md.fnref "naming")
      ])
      (md.fn "naming" "Hostnames match room labels.")
    ];
    expected = ''
      # Hosts[^naming]

      [^naming]: Hostnames match room labels.'';
  };

}
