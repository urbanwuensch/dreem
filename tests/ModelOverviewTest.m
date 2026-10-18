classdef ModelOverviewTest < DreemTestCase
    % modeloverview: one row per fitted model with the fit statistics and settings,
    % the same table exportresults writes to its model overview sheet.
    % Synthetic 3-component data (fitted with 2 and 3 components) and the modelled tutorial.

    properties (Access = private)
        Fitted
    end

    methods (TestClassSetup)
        function fit(tc)
            old = rng;
            tc.addTeardown(@rng,old);
            rng(1,"twister");
            d = SyntheticData.parafacDataset(20);
            tc.Fitted = drEEMtoolbox.fitparafac(d,"fitoverall",f=2:3,starts=3, ...
                convergence=1e-8,parallelization=false,consoleoutput="none");
        end
    end

    methods (Test)
        function noModelsGivesEmptyTable(tc)
            d = SyntheticData.parafacDataset(4);
            tc.verifyEmpty(drEEMtoolbox.modeloverview(d))
            out = evalc("drEEMtoolbox.modeloverview(d)");   % no output: hint is printed
            tc.verifySubstring(out, "No fitted models")
        end

        function oneRowPerModelWithExpectedColumns(tc)
            ov = drEEMtoolbox.modeloverview(tc.Fitted);
            tc.verifyEqual(ov.f, [2;3])
            tc.verifyEqual(string(ov.Properties.VariableNames), ["f","status", ...
                "percentExplained","error","core","percentUnconverged","initialization", ...
                "starts","convergence","constraints","toolbox","modelName"])
        end

        function valuesEqualTheModels(tc)
            ov = drEEMtoolbox.modeloverview(tc.Fitted);
            for k = 1:height(ov)
                m = tc.Fitted.models(ov.f(k));
                tc.verifyEqual(ov.percentExplained(k), m.percentExplained)
                tc.verifyEqual(ov.core(k), m.core)
                tc.verifyEqual(ov.percentUnconverged(k), m.percentUnconverged)
                tc.verifyEqual(ov.starts(k), m.starts)
                tc.verifyEqual(ov.status(k), string(m.status))
            end
        end

        function textColumnsAreStrings(tc)
            ov = drEEMtoolbox.modeloverview(tc.Fitted);
            for v = ["status","initialization","constraints","toolbox","modelName"]
                tc.verifyClass(ov.(v), "string", v)
            end
        end

        function statusFollowsSplitValidation(tc)
            ov = drEEMtoolbox.modeloverview(tc.Fitted);
            tc.verifyEqual(ov.status, ["not yet validated";"not yet validated"])
            s = drEEMtoolbox.splitdataset(tc.Fitted,"blind");
            s = drEEMtoolbox.fitparafac(s,"fitsplits",f=3,starts=3,convergence=1e-8, ...
                parallelization=false,consoleoutput="none");
            ov = drEEMtoolbox.modeloverview(s);
            tc.verifyEqual(ov.status(ov.f==3), "validated")
        end

        function differentSettingsStack(tc)
            % text of different length (here "nway" vs "parafac3w", constraints) must stack
            d = drEEMtoolbox.fitparafac(tc.Fitted,"fitoverall",f=2,starts=1,convergence=1e-4, ...
                constraints="unconstrained",parallelization=false,consoleoutput="none");
            ov = drEEMtoolbox.modeloverview(d);
            tc.verifyEqual(ov.f, [2;3])
            tc.verifyNotEqual(ov.toolbox(1), ov.toolbox(2))
            tc.verifyNotEqual(ov.constraints(1), ov.constraints(2))
        end

        function pcaModel(tc)
            % fitpca replaces all existing models, so PCA and PARAFAC never share a table
            p = drEEMtoolbox.fitpca(tc.Fitted,maxcomp=5,interpolateMissing=false);
            ov = drEEMtoolbox.modeloverview(p);
            tc.verifyEqual(ov.f, 5)
            tc.verifyEqual(ov.modelName, "PCA")
            tc.verifyTrue(isnan(ov.core))
            tc.verifyEqual(ov.percentUnconverged, 0)
        end

        function exportSheetMatchesOverview(tc)
            S = load(tc.examplesFile("tutorial_parafac_modelled.mat"),"samples").samples;
            ov = drEEMtoolbox.modeloverview(S);
            tc.useTempFolder();
            drEEMtoolbox.exportresults(S,5,"results");
            sheet = readtable("results.xlsx",Sheet="PARAFAC model overview", ...
                VariableNamingRule="preserve",TextType="string");
            tc.verifyEqual(sheet.("# of components"), ov.f)
            tc.verifyEqual(sheet.status, ov.status)
            tc.verifyEqual(sheet.percentExplained, ov.percentExplained, RelTol=1e-10)
            expected = repmat("no",height(ov),1);
            expected(ov.f==5) = "yes";
            tc.verifyEqual(sheet.("selected for export"), expected)
        end
    end
end
