return {
    settings = {
        basedpyright = {
            -- ruff sorts imports
            disableOrganizeImports = true,
            analysis = {
                diagnosticSeverityOverrides = {
                    -- Two strings in a row is the normal way to split a long string here
                    reportImplicitStringConcatenation = "none",
                },
            },
        },
    },
}
