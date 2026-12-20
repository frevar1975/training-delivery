@{
    Course = 'AB-650'
    TestedOn = '2026-12-19'
    PowerShell = @{
        Minimum = '5.1'
        Edition = 'Desktop'
        Architecture = 'x64'
        DotNetFrameworkMinimum = '4.7.2'
        DotNetFrameworkReleaseMinimum = 461808
    }
    Modules = @{
        PackageManagement = @{ Minimum = '1.4.4'; Tested = '1.4.8.1'; Profiles = @('Core','Exchange') }
        PowerShellGet = @{ Minimum = '2.2.5'; Tested = '2.2.6'; Profiles = @('Core','Exchange') }
        'Microsoft.Graph.Authentication' = @{ Minimum = '2.41.2'; Tested = '2.41.2'; Profiles = @('Graph') }
        'Microsoft.Graph.Users' = @{ Minimum = '2.41.2'; Tested = '2.41.2'; Profiles = @('Graph') }
        'Microsoft.Graph.Users.Actions' = @{ Minimum = '2.41.2'; Tested = '2.41.2'; Profiles = @('Graph') }
        'Microsoft.Graph.Groups' = @{ Minimum = '2.41.2'; Tested = '2.41.2'; Profiles = @('Graph') }
        'Microsoft.Graph.Identity.DirectoryManagement' = @{ Minimum = '2.41.2'; Tested = '2.41.2'; Profiles = @('Graph') }
        'Microsoft.Graph.Identity.Governance' = @{ Minimum = '2.41.2'; Tested = '2.41.2'; Profiles = @('Graph') }
        ExchangeOnlineManagement = @{ Minimum = '3.11.1'; Tested = '3.11.1'; Profiles = @('Exchange') }
        MicrosoftTeams = @{ Minimum = '8.1.0'; Tested = '8.1.0'; Profiles = @('Teams') }
        'Microsoft.Online.SharePoint.PowerShell' = @{ Minimum = '16.0.0'; Tested = $null; Profiles = @('SharePoint') }
    }
}
