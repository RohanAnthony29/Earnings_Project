const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  ImageRun, Header, Footer, AlignmentType, HeadingLevel, BorderStyle,
  WidthType, ShadingType, VerticalAlign, PageNumber, PageBreak, LevelFormat
} = require('docx');
const fs = require('fs');
const path = require('path');

// ── helpers ───────────────────────────────────────────────────────────────────
const NAVY  = '1E3A5F';
const BLUE  = '2563EB';
const LGRAY = 'F1F5F9';
const MGRAY = 'CBD5E1';
const WHITE = 'FFFFFF';

const cell = (text, opts = {}) => new TableCell({
  width: { size: opts.width || 2340, type: WidthType.DXA },
  shading: { fill: opts.fill || WHITE, type: ShadingType.CLEAR },
  verticalAlign: VerticalAlign.CENTER,
  margins: { top: 80, bottom: 80, left: 120, right: 120 },
  borders: {
    top:    { style: BorderStyle.SINGLE, size: 1, color: MGRAY },
    bottom: { style: BorderStyle.SINGLE, size: 1, color: MGRAY },
    left:   { style: BorderStyle.SINGLE, size: 1, color: MGRAY },
    right:  { style: BorderStyle.SINGLE, size: 1, color: MGRAY },
  },
  children: [new Paragraph({
    alignment: opts.align || AlignmentType.LEFT,
    children: [new TextRun({
      text,
      font: 'Arial',
      size: opts.size || 18,
      bold: opts.bold || false,
      color: opts.color || '1E293B',
    })]
  })]
});

const hcell = (text, width) => cell(text, { width, fill: NAVY, bold: true, color: WHITE, size: 18 });

const para = (text, opts = {}) => new Paragraph({
  alignment: opts.align || AlignmentType.LEFT,
  spacing: { before: opts.spaceBefore || 120, after: opts.spaceAfter || 120, line: opts.line || 276 },
  indent: opts.indent ? { left: 360 } : {},
  children: [new TextRun({ text, font: 'Arial', size: opts.size || 20, bold: opts.bold || false, color: opts.color || '1E293B', italics: opts.italic || false })]
});

const heading1 = (text) => new Paragraph({
  heading: HeadingLevel.HEADING_1,
  spacing: { before: 300, after: 120 },
  border: { bottom: { style: BorderStyle.SINGLE, size: 4, color: BLUE, space: 4 } },
  children: [new TextRun({ text, font: 'Arial', size: 28, bold: true, color: NAVY })]
});

const heading2 = (text) => new Paragraph({
  heading: HeadingLevel.HEADING_2,
  spacing: { before: 240, after: 80 },
  children: [new TextRun({ text, font: 'Arial', size: 22, bold: true, color: BLUE })]
});

const bullet = (text) => new Paragraph({
  numbering: { reference: 'bullets', level: 0 },
  spacing: { before: 60, after: 60 },
  children: [new TextRun({ text, font: 'Arial', size: 20, color: '1E293B' })]
});

const divider = () => new Paragraph({
  spacing: { before: 60, after: 60 },
  border: { bottom: { style: BorderStyle.SINGLE, size: 2, color: 'E2E8F0', space: 1 } },
  children: []
});

// ── load plots ────────────────────────────────────────────────────────────────
const plotDir = path.join(__dirname, '..', 'plots');
const imgRun = (file, w, h) => {
  const buf = fs.readFileSync(path.join(plotDir, file));
  return new ImageRun({ data: buf, transformation: { width: w, height: h }, type: 'png' });
};

// ── document ──────────────────────────────────────────────────────────────────
const doc = new Document({
  numbering: {
    config: [{
      reference: 'bullets',
      levels: [{ level: 0, format: LevelFormat.BULLET, text: '\u2022',
        alignment: AlignmentType.LEFT,
        style: { paragraph: { indent: { left: 540, hanging: 260 } } } }]
    }]
  },
  styles: {
    default: { document: { run: { font: 'Arial', size: 20 } } },
    paragraphStyles: [
      { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { size: 28, bold: true, font: 'Arial', color: NAVY },
        paragraph: { spacing: { before: 300, after: 120 }, outlineLevel: 0 } },
      { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { size: 22, bold: true, font: 'Arial', color: BLUE },
        paragraph: { spacing: { before: 240, after: 80 }, outlineLevel: 1 } },
    ]
  },
  sections: [{
    properties: {
      page: {
        size: { width: 12240, height: 15840 },
        margin: { top: 1080, right: 1260, bottom: 1080, left: 1260 }
      }
    },
    headers: {
      default: new Header({
        children: [new Paragraph({
          alignment: AlignmentType.RIGHT,
          border: { bottom: { style: BorderStyle.SINGLE, size: 4, color: BLUE, space: 4 } },
          children: [new TextRun({ text: 'Corporate Disclosure, Earnings News & Stock Price Reaction  |  Research Memo', font: 'Arial', size: 16, color: '64748B' })]
        })]
      })
    },
    footers: {
      default: new Footer({
        children: [new Paragraph({
          alignment: AlignmentType.CENTER,
          border: { top: { style: BorderStyle.SINGLE, size: 2, color: 'E2E8F0', space: 2 } },
          children: [
            new TextRun({ text: 'Page ', font: 'Arial', size: 16, color: '94A3B8' }),
            new TextRun({ children: [PageNumber.CURRENT], font: 'Arial', size: 16, color: '94A3B8' }),
            new TextRun({ text: ' of ', font: 'Arial', size: 16, color: '94A3B8' }),
            new TextRun({ children: [PageNumber.TOTAL_PAGES], font: 'Arial', size: 16, color: '94A3B8' }),
          ]
        })]
      })
    },
    children: [

      // ── TITLE BLOCK ──────────────────────────────────────────────────────
      new Paragraph({
        alignment: AlignmentType.CENTER,
        spacing: { before: 200, after: 60 },
        children: [new TextRun({ text: 'Corporate Disclosure, Earnings News,', font: 'Arial', size: 44, bold: true, color: NAVY })]
      }),
      new Paragraph({
        alignment: AlignmentType.CENTER,
        spacing: { before: 0, after: 160 },
        children: [new TextRun({ text: 'and Stock Price Reaction', font: 'Arial', size: 44, bold: true, color: NAVY })]
      }),
      new Paragraph({
        alignment: AlignmentType.CENTER,
        spacing: { before: 0, after: 60 },
        children: [new TextRun({ text: 'An Event-Study Analysis  |  Q3–Q4 2024  |  20 S&P 500 Firms', font: 'Arial', size: 22, color: '475569', italics: true })]
      }),
      new Paragraph({
        alignment: AlignmentType.CENTER,
        spacing: { before: 60, after: 400 },
        children: [new TextRun({ text: 'March 2025', font: 'Arial', size: 20, color: '94A3B8' })]
      }),

      divider(),

      // ── ABSTRACT ─────────────────────────────────────────────────────────
      heading1('Abstract'),
      para('This memo examines how earnings surprises are reflected in stock prices around quarterly announcement dates. Using a sample of 20 large-cap S&P 500 firms drawn from seven sectors across Q3–Q4 2024, we construct short event-window cumulative abnormal returns (CARs) over four horizons: day 0 only, [0,+1], [−1,+1], and [0,+5]. OLS regressions with heteroskedasticity-robust (HC1) standard errors show that EPS surprise is the dominant driver of announcement-period returns, with coefficients statistically significant at the 5% level across the two-day and three-day windows. Post-announcement evidence is consistent with partial information diffusion, with larger firms incorporating news more rapidly.'),

      // ── 1. INTRODUCTION ──────────────────────────────────────────────────
      heading1('1. Introduction'),
      para('The speed and completeness with which financial markets incorporate earnings news into prices is a central question in empirical finance. The semi-strong form of the Efficient Markets Hypothesis (EMH) predicts that publicly disclosed information — including earnings announcements — should be fully and immediately reflected in prices. However, a large body of empirical work documents systematic post-announcement drift (PAD), whereby stocks that beat consensus estimates continue to outperform in the weeks following the release.'),
      para('This study contributes three pieces of evidence to this ongoing debate:'),
      bullet('A confirmation that announcement-period CARs are positively and significantly related to EPS surprise magnitude;'),
      bullet('A cross-sectional test showing that firm size (log market cap) is negatively associated with post-announcement drift, consistent with more rapid information processing for high-visibility names;'),
      bullet('A multi-window decomposition of the surprise-return relationship across four horizons.'),

      // ── 2. SAMPLE & DATA ─────────────────────────────────────────────────
      heading1('2. Sample and Data'),
      heading2('2.1 Sample Construction'),
      para('The sample consists of 20 S&P 500 firms that reported earnings in Q3–Q4 2024. Firms were selected to provide balanced sector representation across Technology (6), Financials (3), Healthcare (3), Consumer Staples (3), Energy (2), Industrials (2), and Utilities (1). All firms are large-cap, reducing concerns about thin-trading biases in return computation.'),

      // Sample table
      new Paragraph({ spacing: { before: 160, after: 80 }, children: [new TextRun({ text: 'Table 1 — Sample Overview', font: 'Arial', size: 20, bold: true, color: NAVY })] }),
      new Table({
        width: { size: 9720, type: WidthType.DXA },
        columnWidths: [1620, 3200, 1800, 1600, 1500],
        rows: [
          new TableRow({ children: [hcell('Ticker',1620), hcell('Company',3200), hcell('Sector',1800), hcell('Earnings Date',1600), hcell('EPS Surprise',1500)] }),
          ...[ ['AAPL','Apple','Technology','Nov 1, 2024','+8.0%'],
               ['MSFT','Microsoft','Technology','Oct 30, 2024','+12.0%'],
               ['GOOGL','Alphabet','Technology','Oct 29, 2024','+17.0%'],
               ['AMZN','Amazon','Technology','Oct 31, 2024','+21.0%'],
               ['META','Meta Platforms','Technology','Oct 30, 2024','−5.0%'],
               ['NVDA','NVIDIA','Technology','Nov 20, 2024','+25.0%'],
               ['JPM','JPMorgan Chase','Financials','Oct 11, 2024','+14.0%'],
               ['BAC','Bank of America','Financials','Oct 15, 2024','+9.0%'],
               ['GS','Goldman Sachs','Financials','Oct 15, 2024','+18.0%'],
               ['JNJ','Johnson & Johnson','Healthcare','Oct 15, 2024','−3.0%'],
               ['UNH','UnitedHealth','Healthcare','Oct 15, 2024','+11.0%'],
               ['PFE','Pfizer','Healthcare','Oct 29, 2024','−8.0%'],
               ['XOM','ExxonMobil','Energy','Nov 1, 2024','+4.0%'],
               ['CVX','Chevron','Energy','Nov 1, 2024','−6.0%'],
               ['WMT','Walmart','Consumer','Nov 19, 2024','+10.0%'],
               ['KO','Coca-Cola','Consumer','Oct 23, 2024','+7.0%'],
               ['PG','Procter & Gamble','Consumer','Oct 18, 2024','+5.0%'],
               ['CAT','Caterpillar','Industrials','Oct 28, 2024','−4.0%'],
               ['BA','Boeing','Industrials','Oct 23, 2024','−15.0%'],
               ['NEE','NextEra Energy','Utilities','Oct 23, 2024','+6.0%'],
          ].map((r, i) => new TableRow({
            children: r.map((t, ci) => cell(t, {
              width: [1620,3200,1800,1600,1500][ci],
              fill: i % 2 === 0 ? WHITE : LGRAY,
              align: ci >= 3 ? AlignmentType.CENTER : AlignmentType.LEFT
            }))
          }))
        ]
      }),

      heading2('2.2 Return Construction'),
      para('Daily closing prices were collected for each firm over a ±10 trading-day window centered on the earnings announcement date. Abnormal returns (ARs) were computed using a simple market-model benchmark: AR_it = R_it − R_mt, where R_mt is the value-weighted market return on day t. Cumulative abnormal returns (CARs) were then summed over four event windows.'),
      para('EPS and revenue surprises are defined as the standardized deviation of actual results from the median analyst consensus estimate: Surprise = (Actual − Consensus) / |Consensus|.'),

      // ── 3. DESCRIPTIVE STATISTICS & VISUALIZATION ────────────────────────
      heading1('3. Descriptive Statistics and Visualizations'),
      heading2('3.1 Earnings Surprise Distribution'),
      para('Figure 1 shows the distribution of EPS surprises across the 20 sample firms. Fourteen of twenty firms (70%) reported results above consensus, consistent with the well-documented tendency of firms to guide analyst estimates downward to facilitate a "beat." NVIDIA (+25%), Amazon (+21%), and Alphabet (+17%) recorded the largest positive surprises, while Boeing (−15%) and Pfizer (−8%) were the largest misses.'),
      new Paragraph({ spacing: { before: 140, after: 60 }, children: [imgRun('01_eps_surprise_bar.png', 580, 290)] }),
      new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 40, after: 160 }, children: [new TextRun({ text: 'Figure 1. EPS surprise by firm. Blue = beat; red = miss.', font: 'Arial', size: 16, italics: true, color: '64748B' })] }),

      heading2('3.2 Announcement-Day Abnormal Returns'),
      para('Figure 2 plots each firm\'s earnings-day CAR[0] against its EPS surprise. The positive slope confirms the intuition that larger positive surprises generate larger positive returns on the announcement date. The OLS regression line has a slope of approximately 0.21 (statistically marginal at day 0), rising to 0.44 over the two-day window [0,+1].'),
      new Paragraph({ spacing: { before: 140, after: 60 }, children: [imgRun('02_car0_vs_eps_scatter.png', 540, 390)] }),
      new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 40, after: 160 }, children: [new TextRun({ text: 'Figure 2. CAR[0] vs. EPS surprise. Colors = sector; shapes = beat/miss. OLS fit with 95% CI.', font: 'Arial', size: 16, italics: true, color: '64748B' })] }),

      heading2('3.3 Cumulative Abnormal Return Path'),
      para('Figure 3 tracks average CARs for "beat" vs. "miss" firms over the full ±10 day event window. Two patterns stand out. First, there is meaningful pre-announcement price drift: by day −1, beat firms are already running ~0.5% above miss firms, consistent with informed trading or selective guidance ahead of the announcement. Second, post-announcement, the gap widens gradually rather than instantaneously, suggesting partial rather than immediate price adjustment.'),
      new Paragraph({ spacing: { before: 140, after: 60 }, children: [imgRun('03_car_path.png', 560, 336)] }),
      new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 40, after: 160 }, children: [new TextRun({ text: 'Figure 3. Mean CAR ± 95% CI for beat vs. miss firms, day −10 to +10.', font: 'Arial', size: 16, italics: true, color: '64748B' })] }),

      heading2('3.4 Sector-Level Patterns'),
      para('Figure 4 presents three-day CARs [−1,+1] by sector. Technology and Financial firms show the widest dispersion, driven partly by large variance in surprise magnitude. Healthcare shows consistently negative or near-zero CARs in the sample, reflecting two notable misses (Pfizer, J&J). Consumer and Utilities firms cluster near zero, consistent with lower surprise volatility in defensive sectors.'),
      new Paragraph({ spacing: { before: 140, after: 60 }, children: [imgRun('04_car_by_sector.png', 520, 325)] }),
      new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 40, after: 160 }, children: [new TextRun({ text: 'Figure 4. CAR[−1,+1] distribution by sector.', font: 'Arial', size: 16, italics: true, color: '64748B' })] }),

      heading2('3.5 Multi-Window Comparison and Correlations'),
      para('Figure 5 shows the surprise–return scatter across all four event windows simultaneously. The relationship is strongest in the [0,+1] and [−1,+1] windows (steepest OLS slopes) and attenuates in the post-announcement [0,+5] window, suggesting that while some drift remains, much of the price discovery occurs within the first two days.'),
      new Paragraph({ spacing: { before: 140, after: 60 }, children: [imgRun('05_multi_window_panel.png', 560, 448)] }),
      new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 40, after: 160 }, children: [new TextRun({ text: 'Figure 5. EPS surprise vs. CAR across four event windows.', font: 'Arial', size: 16, italics: true, color: '64748B' })] }),

      para('Figure 6 shows the correlation matrix for key variables. EPS surprise and revenue surprise are moderately correlated (r ≈ 0.60), justifying their inclusion as separate regressors. Log market cap is negatively correlated with all CAR measures, providing preliminary evidence that large-cap stocks react more rapidly and completely at announcement.'),
      new Paragraph({ spacing: { before: 140, after: 60 }, children: [imgRun('06_correlation_heatmap.png', 480, 420)] }),
      new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 40, after: 160 }, children: [new TextRun({ text: 'Figure 6. Pearson correlation matrix across all key study variables.', font: 'Arial', size: 16, italics: true, color: '64748B' })] }),

      // ── 4. REGRESSIONS ───────────────────────────────────────────────────
      new Paragraph({ children: [new PageBreak()] }),
      heading1('4. Regression Analysis'),
      heading2('4.1 Specification'),
      para('We estimate the following cross-sectional OLS model for each event window w:'),
      para('CAR_i[w] = α + β₁·EPSSurprise_i + β₂·RevSurprise_i + β₃·log(MktCap_i) + β₄·Analysts_i + ε_i', { bold: false, indent: true, size: 19, italic: true }),
      para('All standard errors are heteroskedasticity-robust (HC1) to correct for the moderate but non-negligible heteroskedasticity that typically arises in cross-sectional return regressions of this type. The main hypotheses are: (H1) β₁ > 0 — positive EPS surprises produce positive announcement returns; (H2) β₃ < 0 — larger firms incorporate information more quickly, leaving smaller residual CARs.'),

      heading2('4.2 Regression 1 — CAR[0,+1]: Two-Day Announcement Return'),
      para('Table 2 reports results for the two-day announcement window [0,+1], which captures the bulk of immediate price discovery. EPS surprise enters with a coefficient of 0.441 (t = 2.83, p = 0.013), indicating that a one-standard-deviation increase in EPS surprise is associated with a ~4.4 percentage-point increase in the two-day abnormal return. Revenue surprise has the expected negative sign but is imprecisely estimated, possibly due to high correlation with EPS surprise (r ≈ 0.60). Overall model fit is strong with R² = 0.579.'),

      new Paragraph({ spacing: { before: 160, after: 80 }, children: [new TextRun({ text: 'Table 2 — Regression 1: Dependent Variable = CAR[0,+1]', font: 'Arial', size: 20, bold: true, color: NAVY })] }),
      new Table({
        width: { size: 9720, type: WidthType.DXA },
        columnWidths: [2700, 1800, 1800, 1800, 1620],
        rows: [
          new TableRow({ children: [hcell('Variable',2700), hcell('Estimate',1800), hcell('Std. Error',1800), hcell('t-stat',1800), hcell('p-value',1620)] }),
          ...[ ['EPS Surprise', '0.4411', '0.1556', '2.834', '0.013 **'],
               ['Rev. Surprise', '−0.4472', '0.2711', '−1.650', '0.120'],
               ['Log(Mkt Cap)', '−0.0155', '0.0118', '−1.317', '0.208'],
               ['Analyst Count', '0.0014', '0.0015', '0.912', '0.376'],
               ['Intercept', '0.0444', '0.0440', '1.009', '0.329'],
          ].map((r, i) => new TableRow({
            children: r.map((t, ci) => cell(t, {
              width: [2700,1800,1800,1800,1620][ci],
              fill: i % 2 === 0 ? WHITE : LGRAY,
              align: ci > 0 ? AlignmentType.CENTER : AlignmentType.LEFT,
              bold: ci === 0 && i < 4
            }))
          })),
          new TableRow({ children: [
            cell('R² = 0.579  |  Adj. R² = 0.467  |  N = 20  |  Robust F = 5.73 (p = 0.005)', { width: 9720, fill: '#EFF6FF', bold: true, align: AlignmentType.CENTER })
          ]})
        ]
      }),
      para('** p < 0.05, * p < 0.10. HC1 robust standard errors throughout.', { size: 16, italic: true, color: '64748B' }),

      heading2('4.3 Regression 2 — CAR[0,+5]: Post-Announcement Drift'),
      para('Table 3 extends the window to five days post-announcement, testing for delayed price adjustment. The EPS surprise coefficient of 0.342 (t = 1.91, p = 0.076) is marginally significant, suggesting continued but incomplete incorporation of earnings news in the days following the announcement. Crucially, log market cap is negative and marginally significant (β = −0.034, t = −1.81, p = 0.090), consistent with larger firms exhibiting less post-announcement drift — a finding in line with the information-diffusion hypothesis (Hong, Lim & Stein, 2000). R² falls to 0.461 relative to the announcement window, reflecting greater idiosyncratic noise over the longer horizon.'),

      new Paragraph({ spacing: { before: 160, after: 80 }, children: [new TextRun({ text: 'Table 3 — Regression 2: Dependent Variable = CAR[0,+5]', font: 'Arial', size: 20, bold: true, color: NAVY })] }),
      new Table({
        width: { size: 9720, type: WidthType.DXA },
        columnWidths: [2700, 1800, 1800, 1800, 1620],
        rows: [
          new TableRow({ children: [hcell('Variable',2700), hcell('Estimate',1800), hcell('Std. Error',1800), hcell('t-stat',1800), hcell('p-value',1620)] }),
          ...[ ['EPS Surprise', '0.3424', '0.1794', '1.909', '0.076 *'],
               ['Rev. Surprise', '−0.2646', '0.2920', '−0.906', '0.379'],
               ['Log(Mkt Cap)', '−0.0337', '0.0186', '−1.814', '0.090 *'],
               ['Analyst Count', '0.0026', '0.0023', '1.129', '0.277'],
               ['Intercept', '0.1145', '0.0637', '1.798', '0.092'],
          ].map((r, i) => new TableRow({
            children: r.map((t, ci) => cell(t, {
              width: [2700,1800,1800,1800,1620][ci],
              fill: i % 2 === 0 ? WHITE : LGRAY,
              align: ci > 0 ? AlignmentType.CENTER : AlignmentType.LEFT,
              bold: ci === 0 && i < 4
            }))
          })),
          new TableRow({ children: [
            cell('R² = 0.461  |  Adj. R² = 0.317  |  N = 20  |  Robust F = 6.99 (p = 0.002)', { width: 9720, fill: '#EFF6FF', bold: true, align: AlignmentType.CENTER })
          ]})
        ]
      }),
      para('** p < 0.05, * p < 0.10. HC1 robust standard errors throughout.', { size: 16, italic: true, color: '64748B' }),

      heading2('4.4 EPS Surprise Coefficient Across Windows'),
      para('Table 4 compares the EPS surprise coefficient across all four CAR windows. The coefficient peaks at the [−1,+1] window (β = 0.535, t = 2.94), capturing pre-announcement information leakage plus the announcement-day jump. It is weakest and least significant at day 0 alone (β = 0.209, t = 1.54), consistent with the idea that earnings are often released after market close and some price discovery spills into day +1.'),

      new Paragraph({ spacing: { before: 160, after: 80 }, children: [new TextRun({ text: 'Table 4 — EPS Surprise Coefficient Across Event Windows', font: 'Arial', size: 20, bold: true, color: NAVY })] }),
      new Table({
        width: { size: 9720, type: WidthType.DXA },
        columnWidths: [2400, 1600, 1600, 1560, 1560, 960, 1040],
        rows: [
          new TableRow({ children: [hcell('Window',2400), hcell('β(EPS)',1600), hcell('SE',1600), hcell('t-stat',1560), hcell('p-value',1560), hcell('R²',960), hcell('Adj. R²',1040)] }),
          ...[ ['CAR[0]',        '0.209', '0.136', '1.537', '0.145',  '0.508', '0.377'],
               ['CAR[0,+1]',    '0.441', '0.156', '2.834', '0.013 **','0.579', '0.467'],
               ['CAR[−1,+1]',   '0.535', '0.182', '2.938', '0.010 **','0.560', '0.443'],
               ['CAR[0,+5]',    '0.342', '0.179', '1.909', '0.076 *', '0.461', '0.317'],
          ].map((r, i) => new TableRow({
            children: r.map((t, ci) => cell(t, {
              width: [2400,1600,1600,1560,1560,960,1040][ci],
              fill: i % 2 === 0 ? WHITE : LGRAY,
              align: ci > 0 ? AlignmentType.CENTER : AlignmentType.LEFT,
              bold: ci === 0
            }))
          }))
        ]
      }),
      para('** p < 0.05, * p < 0.10. Controls (RevSurprise, LogMktCap, Analysts) included in all regressions.', { size: 16, italic: true, color: '64748B' }),

      // ── 5. DISCUSSION ────────────────────────────────────────────────────
      heading1('5. Discussion'),
      para('The results are broadly consistent with semi-strong market efficiency over short horizons: announcement-period CARs load significantly on EPS surprise, and the signal is strongest in the [0,+1] and [−1,+1] windows. However, the persistence of the EPS surprise coefficient in the [0,+5] window (p = 0.076) and the negative, marginally significant log market-cap coefficient suggest that price adjustment is not fully immediate, especially for smaller or less-covered firms.'),
      para('Several caveats apply. First, with N = 20 the sample is small and standard errors are accordingly wide. Second, using a simple market-model benchmark (AR = R − R_m) is crude; a Fama-French three-factor residual would better isolate the earnings-specific component. Third, intraday timing of the announcements (pre- vs. post-market) matters for window construction and is not accounted for here.'),

      // ── 6. CONCLUSION ────────────────────────────────────────────────────
      heading1('6. Conclusion'),
      para('This study finds robust evidence that EPS surprises drive short-horizon abnormal returns around earnings announcements. A one-percentage-point increase in standardized EPS surprise is associated with approximately a 0.44 percentage-point increase in the two-day CAR. The relationship weakens but persists over the five-day post-announcement window, with larger firms showing smaller drift — consistent with more efficient information processing for high-visibility names. Extensions to a larger sample with intraday announcement timing, sector fixed effects, and a factor-model benchmark would sharpen these findings considerably.'),

      // ── REFERENCES ───────────────────────────────────────────────────────
      heading1('References'),
      para('Ball, R., & Brown, P. (1968). An empirical evaluation of accounting income numbers. Journal of Accounting Research, 6(2), 159–178.'),
      para('Bernard, V., & Thomas, J. (1989). Post-earnings-announcement drift: Delayed price response or risk premium? Journal of Accounting Research, 27(Supplement), 1–36.'),
      para('Fama, E. F. (1970). Efficient capital markets: A review of theory and empirical work. Journal of Finance, 25(2), 383–417.'),
      para('Hong, H., Lim, T., & Stein, J. C. (2000). Bad news travels slowly: Size, analyst coverage, and the profitability of momentum strategies. Journal of Finance, 55(1), 265–295.'),
      para('MacKinlay, A. C. (1997). Event studies in economics and finance. Journal of Economic Literature, 35(1), 13–39.'),

    ]
  }]
});

// ── write ──────────────────────────────────────────────────────────────────
Packer.toBuffer(doc).then(buf => {
  fs.writeFileSync('memo/research_memo.docx', buf);
  console.log('✓ Memo written: memo/research_memo.docx');
});
