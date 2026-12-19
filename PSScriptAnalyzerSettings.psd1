@{
    Severity     = @('Error', 'Warning')
    ExcludeRules = @(
        'PSAvoidUsingWriteHost'          # demo.ps1 i les proves escriuen a la pantalla a propòsit
        'PSReviewUnusedParameter'        # no veu els paràmetres que es fan servir dins de blocs d'esdeveniments
        'PSUseSingularNouns'             # «accés» no és un plural anglès
    )
}
