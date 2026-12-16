{ ... }@baseArgs:
let
  regex = string: string;

  cfg = {
    colors = {
      regex = rec {
        default = "#fff";
        defaultBG = "#77F2";
        tag = "#666";

        anchor = "#B40";
        quantifier = "#1899f4";
        reference = "#00d4b8"; # Backreferences
        external = "#ff3dff"; # External substitions (value changes depending on external factors)

        escapingChar = "#da70d6FF";
        escapedChar = "#ffbffcff";

        groupExpression = "#0F0F";
        groupBracket = "#0B0F";
        groupBGFirst = "#00FF0020";
        groupBGOther = "#00FF0015";
        groupOverline = "#00FF0050";

        charClass = "#F90F";
        charSet = charClass;
        charSetBG = "#b26b00AA";
      };
    };

    patterns = {
      noEscape = regex ''(?<=(?:^|[^\\])(?:\\\\)*)'';
      # NOTE: Nix quote sequences can be found under https://nix.dev/manual/nix/2.24/language/syntax - `These special characters are escaped as follows`
      # NOTE: It requires this awkward format instead of just `'''(?:['$]|\\.)` due to the highlight-regex parsing
      nixQuoteSequences = regex ''(?<nixEscape>'''['$]|'''\\.)''; # ''', ''$, ''\*
    };
  };

  args = baseArgs // { inherit cfg regex; };
in
[
  {
    languageIds = [ "nix" ];
    name = "Regular expressions";
    # NOTE: Most regexes here will look broken, since they set up rules for their own parsing
    regexes = [
      {
        "_name" = "Explicit regex";
        regex = ''(?<pre>\bregexp?\s*=|(?<tag>\bregexp?))\s*(?<quote>\'\'|'|")(?<regex>(?:.*?${cfg.patterns.nixQuoteSequences}?)+?)${cfg.patterns.noEscape}\k<quote>'';
        regexFlag = "g";
        regexLimit = 1000;

        decorations = [
          {
            index = "tag";
            color = cfg.colors.regex.tag;
          }
          {
            index = "regex";
            color = cfg.colors.regex.default;
            backgroundColor = cfg.colors.regex.defaultBG;
          }
        ];

        # TODO: Make a general nix regex rule list
        regexes = (import ./regex.nix args) ++ [
          #region Nix sequences
          {
            "_name" = "Nix sequences";
            index = "regex";
            # NOTE: Backslash before `{` is to break up Nix's substition pattern, otherwise it's pointless
            regex = ''(${cfg.patterns.nixQuoteSequences}|(?<!\'\')\$\{.*?})'';
            regexFlag = "g";
            regexLimit = 1000;
            decorations = [
              {
                index = 0;
                color = cfg.colors.regex.external;
              }
            ];
          } #endregion
        ];
      }

      {
        "_name" = "Mango window_rule definitions";
        # Scope the field rules to the window_rule list. The non-greedy match is
        # sufficient here because window rules are strings and do not contain `]`.
        regex = ''\bwindow_rule\s*=\s*(?:\blet\b\s+[\s\S]*?\s+\bin\b\s+)?\[[\s\S]*?\]'';
        regexFlag = "g";
        regexLimit = 1000;

        regexes =
          let
            mangoRegexes = field: [
              {
                "_name" = "Mango window rule ${field} regex";
                regex = ''(?<quote>\'\'|'|").*?(?<pre>\b${field}:\s*)(?<regex>(?:.*?${cfg.patterns.nixQuoteSequences}?)+?)(?=${cfg.patterns.noEscape},|${cfg.patterns.noEscape}\k<quote>)'';
                regexFlag = "g";
                regexLimit = 1000;

                decorations = [
                  {
                    index = "regex";
                    color = cfg.colors.regex.default;
                    backgroundColor = cfg.colors.regex.defaultBG;
                  }
                ];

                regexes = (import ./regex.nix args) ++ [
                  #region Nix sequences
                  {
                    "_name" = "Nix sequences";
                    index = "regex";
                    # NOTE: Backslash before `{` is to break up Nix's substition pattern, otherwise it's pointless
                    regex = ''(${cfg.patterns.nixQuoteSequences}|(?<!\'\')\$\{.*?})'';
                    regexFlag = "g";
                    regexLimit = 1000;
                    decorations = [
                      {
                        index = 0;
                        color = cfg.colors.regex.external;
                      }
                    ];
                  } #endregion
                ];
              }
            ];
          in
          (mangoRegexes "app_id") ++
          (mangoRegexes "title");
      }
    ];
  }
]
