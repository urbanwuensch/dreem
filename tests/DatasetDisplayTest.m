classdef DatasetDisplayTest < DreemTestCase
    % Displaying a drEEMdataset (no semicolon, disp) shows a compact summary
    % (drEEMdataset.displayScalarObject). The summary must never fall back to the
    % default display ("summary not available"), and arrays keep the default display.

    methods (Test)
        function emptyDatasetShowsSummary(tc)
            out = shown(drEEMdataset.create);
            tc.verifySubstring(out, "drEEMdataset with 0 samples")
            tc.verifySubstring(out, "EEMs        none")
            tc.verifySubstring(out, "absorbance  none")
            verifyNoFallback(tc,out)
        end

        function tutorialDatasetShowsRangesAndStatus(tc)
            L = load(fullfile(tc.RepoRoot,"toolbox","examples","tutorial_01_imported.mat"),"samples");
            S = L.samples;
            out = shown(S);
            tc.verifySubstring(out, sprintf("drEEMdataset with %d samples", S.nSample))
            tc.verifySubstring(out, sprintf("Ex %g-%g nm (%d)", min(S.Ex), max(S.Ex), S.nEx))
            tc.verifySubstring(out, sprintf("Em %g-%g nm (%d)", min(S.Em), max(S.Em), S.nEm))
            tc.verifySubstring(out, sprintf("absorbance  %g-%g nm", min(S.absWave), max(S.absWave)))
            [~,names] = drEEMstatus.getCurrent(S.status);
            for k = 1:numel(names)
                tc.verifySubstring(out, string(names{k}))
            end
            tc.verifySubstring(out, "history")
            verifyNoFallback(tc,out)
        end

        function missingShareIsReported(tc)
            d = SyntheticData.parafacDataset(4);
            out = shown(d);
            tc.verifySubstring(out, "0.0% missing")
            d = drEEMtoolbox.zapnoise(d, true(1,d.nSample), [300 340], []);   % NaN Em 300-340 in all samples
            share = 100*mean(isnan(d.X),"all");
            tc.verifySubstring(shown(d), sprintf("%.1f%% missing", share))
        end

        function modelsAreListedWithStatus(tc)
            d = SyntheticData.parafacDataset(10);
            d = drEEMtoolbox.fitparafac(d,"fitoverall",f=3,starts=2,convergence=1e-4, ...
                parallelization=false,consoleoutput="none");
            out = shown(d);
            tc.verifySubstring(out, "models      PARAFAC 3 (not yet validated)")
            verifyNoFallback(tc,out)
        end

        function arraysKeepDefaultDisplay(tc)
            d = SyntheticData.parafacDataset(4);
            out = shown([d; d]);
            tc.verifyFalse(contains(out, "drEEMdataset with"), "arrays should use the default display")
        end
    end
end

function out = shown(d)
out = string(evalc("disp(d)"));
end

function verifyNoFallback(tc,out)
tc.verifyFalse(contains(out, "summary not available"), "summary fell back to the default display: " + out)
end
