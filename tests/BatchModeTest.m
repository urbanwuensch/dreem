classdef BatchModeTest < DreemTestCase
    % Batch mode (matlab -batch, used by agents and CI): methods that would wait for a
    % person to close a window must error instead of hanging, and diagnostic modes must
    % still run without waiting. Batch mode is simulated with drEEMtoolbox.isinteractive(false).
    %
    % If a guard is missing, the diagnostic-mode tests below hang instead of failing.

    properties (Access = private)
        St
    end

    methods (TestClassSetup)
        function prepare(tc)
            tc.St = ProcessingCases.stages(tc.RepoRoot);
        end
    end

    methods (TestMethodSetup)
        function simulateBatch(tc)
            drEEMtoolbox.isinteractive(false);
            tc.addTeardown(@() drEEMtoolbox.isinteractive([]));
        end
    end

    methods (Test)
        function overrideWorks(tc)
            tc.verifyFalse(drEEMtoolbox.isinteractive)
            drEEMtoolbox.isinteractive([]);
            tc.verifyEqual(drEEMtoolbox.isinteractive, ~batchStartupOptionUsed)
        end

        %% blocking calls error
        function handlescatterGuiErrors(tc)
            [~] = tc.verifyError(@() drEEMtoolbox.handlescatter(tc.St.R), "drEEM:needsInteractiveSession")
        end

        function handlescatterPlotErrors(tc)
            opt = tc.St.opt;
            opt.plot = true;
            [~] = tc.verifyError(@() drEEMtoolbox.handlescatter(tc.St.R,opt), "drEEM:needsInteractiveSession")
        end

        function rmspikesDetailsErrors(tc)
            [~] = tc.verifyError(@() drEEMtoolbox.rmspikes(tc.St.H,details=true), "drEEM:needsInteractiveSession")
        end

        function pickpeaksDetailsErrors(tc)
            [~] = tc.verifyError(@() drEEMtoolbox.pickpeaks(tc.St.H,details=true), "drEEM:needsInteractiveSession")
        end

        function fitslopesDetailsErrors(tc)
            [~] = tc.verifyError(@() drEEMtoolbox.fitslopes(tc.St.A,details=true), "drEEM:needsInteractiveSession")
        end

        function changestatusErrors(tc)
            samples = tc.St.S;
            [~] = tc.verifyError(@() drEEMtoolbox.changestatus(samples), "drEEM:needsInteractiveSession")
        end

        function importWithUnknownStatusErrors(tc)
            tc.useTempFolder();
            tc.writeEEMs(["a_EEM.csv","b_EEM.csv"], 250:10:300, 300:5:400);
            [~] = tc.verifyError(@() drEEMtoolbox.importeems("*_EEM.csv"), "drEEM:needsInteractiveSession")
        end

        %% diagnostic modes run without waiting (details switched off)
        function rmspikesDiagnosticReturns(tc)
            drEEMtoolbox.rmspikes(tc.St.H,thresholdFactor=30);
            tc.verifyNotEmpty(findall(groot,"Type","figure"))
        end

        function pickpeaksDiagnosticReturns(tc)
            drEEMtoolbox.pickpeaks(tc.St.H);
            tc.verifyNotEmpty(findall(groot,"Type","figure"))
        end

        function fitslopesDiagnosticReturns(tc)
            drEEMtoolbox.fitslopes(tc.St.A);
            tc.verifyNotEmpty(findall(groot,"Type","figure"))
        end

        %% the update prompt becomes a message
        function updatePromptPrintsInstead(tc)
            out = evalc('drEEMtoolbox.interactiveupdate(''https://example.org/dreem.mltbx'')');
            tc.verifySubstring(out, "newer version")
        end
    end
end
