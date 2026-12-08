<#
    .SYNOPSIS
        Unit test for DSC_SmbServerConfiguration DSC resource.

    .NOTES
#>

# Suppressing this rule because Script Analyzer does not understand Pester's syntax.
[System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '')]
param ()

BeforeDiscovery {
    try
    {
        if (-not (Get-Module -Name 'DscResource.Test'))
        {
            # Assumes dependencies has been resolved, so if this module is not available, run 'noop' task.
            if (-not (Get-Module -Name 'DscResource.Test' -ListAvailable))
            {
                # Redirect all streams to $null, except the error stream (stream 2)
                & "$PSScriptRoot/../../build.ps1" -Tasks 'noop' 2>&1 4>&1 5>&1 6>&1 > $null
            }

            # If the dependencies has not been resolved, this will throw an error.
            Import-Module -Name 'DscResource.Test' -Force -ErrorAction 'Stop'
        }
    }
    catch [System.IO.FileNotFoundException]
    {
        throw 'DscResource.Test module dependency not found. Please run ".\build.ps1 -ResolveDependency -Tasks build" first.'
    }
}

BeforeAll {
    $script:dscModuleName = 'ComputerManagementDsc'
    $script:dscResourceName = 'DSC_SmbServerConfiguration'

    $script:testEnvironment = Initialize-TestEnvironment `
        -DSCModuleName $script:dscModuleName `
        -DSCResourceName $script:dscResourceName `
        -ResourceType 'Mof' `
        -TestType 'Unit'

    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '..\TestHelpers\CommonTestHelper.psm1')

    $PSDefaultParameterValues['InModuleScope:ModuleName'] = $script:dscResourceName
    $PSDefaultParameterValues['Mock:ModuleName'] = $script:dscResourceName
    $PSDefaultParameterValues['Should:ModuleName'] = $script:dscResourceName
}

AfterAll {
    $PSDefaultParameterValues.Remove('InModuleScope:ModuleName')
    $PSDefaultParameterValues.Remove('Mock:ModuleName')
    $PSDefaultParameterValues.Remove('Should:ModuleName')

    Restore-TestEnvironment -TestEnvironment $script:testEnvironment

    # Unload the module being tested so that it doesn't impact any other tests.
    Get-Module -Name $script:dscResourceName -All | Remove-Module -Force

    # Remove module common test helper.
    Get-Module -Name 'CommonTestHelper' -All | Remove-Module -Force
}

Describe 'DSC_SmbServerConfiguration\Get-TargetResource' -Tag 'Get' {
    Context 'When getting the Target Resource information' {
        It 'Should get the current SMB server configuration state' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $SmbServerConfiguration = Get-TargetResource -IsSingleInstance Yes

                $SmbServerConfiguration.EnableSMB1Protocol | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.AnnounceComment | Should -BeOfType String
                $SmbServerConfiguration.AnnounceServer | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.AsynchronousCredits | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.AuditSmb1Access | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.AutoDisconnectTimeout | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.AutoShareServer | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.AutoShareWorkstation | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.CachedOpenLimit | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.DurableHandleV2TimeoutInSeconds | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableAuthenticateUserSharing | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableDownlevelTimewarp | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableForcedLogoff | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableLeasing | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableMultiChannel | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableOplocks | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableSecuritySignature | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableSMB2Protocol | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableStrictNameChecking | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EncryptData | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.IrpStackSize | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.KeepAliveTime | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.MaxChannelPerSession | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.MaxMpxCount | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.MaxSessionPerConnection | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.MaxThreadsPerQueue | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.MaxWorkItems | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.NullSessionPipes | Should -BeOfType String
                $SmbServerConfiguration.NullSessionShares | Should -BeOfType String
                $SmbServerConfiguration.OplockBreakWait | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.PendingClientTimeoutInSeconds | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.RejectUnencryptedAccess | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.RequireSecuritySignature | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.ServerHidden | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.Smb2CreditsMax | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.Smb2CreditsMin | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.SmbServerNameHardeningLevel | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.TreatHostAsStableStorage | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.ValidateAliasNotCircular | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.ValidateShareScope | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.ValidateShareScopeNotAliased | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.ValidateTargetName | Should -Not -BeNullOrEmpty
            }
        }
    }

    Context 'When Get-SmbServerConfiguration returns the property AutoDisconnectTimeout' {
        BeforeAll {
            Mock -CommandName Get-SmbServerConfiguration -MockWith {
                return [PSCustomObject] @{
                    AutoDisconnectTimeout = 15
                    EnableSMB1Protocol    = $false
                }
            }
        }

        It 'Should return the value of AutoDisconnectTimeout' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $result = Get-TargetResource -IsSingleInstance 'Yes'

                $result.AutoDisconnectTimeout | Should -Be 15
                $result.EnableSMB1Protocol | Should -BeFalse
            }
        }
    }

    Context 'When Get-SmbServerConfiguration returns both AutoDisconnectTimeout and AutoDisconnectTimeoutInMinutesV1' {
        BeforeAll {
            Mock -CommandName Get-SmbServerConfiguration -MockWith {
                return [PSCustomObject] @{
                    AutoDisconnectTimeout            = 15
                    AutoDisconnectTimeoutInMinutesV1 = 20
                }
            }
        }

        It 'Should return the value of AutoDisconnectTimeout' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $result = Get-TargetResource -IsSingleInstance 'Yes'

                $result.AutoDisconnectTimeout | Should -Be 15
            }
        }
    }

    Context 'When Get-SmbServerConfiguration returns AutoDisconnectTimeoutInMinutesV1 and AutoDisconnectTimeoutInSecondsV2' {
        Context 'When AutoDisconnectTimeoutInMinutesV1 is <minutes>' -ForEach @(
            @{
                minutes = 20
            }
            @{
                minutes = 0
            }
        ) {
            BeforeAll {
                Mock -CommandName Get-SmbServerConfiguration -MockWith {
                    return [PSCustomObject] @{
                        AutoDisconnectTimeoutInMinutesV1 = [System.UInt32] $minutes
                        AutoDisconnectTimeoutInSecondsV2 = [System.UInt32] 900
                        EnableSMB1Protocol               = $false
                    }
                }
            }

            It 'Should return the minutes as AutoDisconnectTimeout' {
                InModuleScope -Parameters $_ -ScriptBlock {
                    Set-StrictMode -Version 1.0

                    $result = Get-TargetResource -IsSingleInstance 'Yes'

                    $result.AutoDisconnectTimeout | Should -BeExactly $minutes
                    $result.AutoDisconnectTimeout | Should -BeOfType [System.UInt32]
                    $result.EnableSMB1Protocol | Should -BeFalse
                    $result.ContainsKey('AutoDisconnectTimeoutInMinutesV1') | Should -BeFalse
                    $result.ContainsKey('AutoDisconnectTimeoutInSecondsV2') | Should -BeFalse
                }
            }
        }
    }

    Context 'When Get-SmbServerConfiguration returns nothing' {
        BeforeAll {
            Mock -CommandName Get-SmbServerConfiguration
        }

        It 'Should return AutoDisconnectTimeout as $null without throwing' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $result = Get-TargetResource -IsSingleInstance 'Yes'

                $result.IsSingleInstance | Should -Be 'Yes'
                $result.ContainsKey('AutoDisconnectTimeout') | Should -BeTrue
                $result.AutoDisconnectTimeout | Should -BeNullOrEmpty
            }
        }
    }
}

Describe 'DSC_SmbServerConfiguration\Test-TargetResource' -Tag 'Test' {
    Context 'When the SMB Server is in the desired state' {
        BeforeAll {
            Mock -CommandName Get-SmbServerConfiguration {
                return @{
                    AnnounceComment                 = ''
                    AnnounceServer                  = $false
                    AsynchronousCredits             = 64
                    AuditSmb1Access                 = $false
                    AutoDisconnectTimeout           = 15
                    AutoShareServer                 = $true
                    AutoShareWorkstation            = $true
                    CachedOpenLimit                 = 10
                    DurableHandleV2TimeoutInSeconds = 180
                    EnableAuthenticateUserSharing   = $false
                    EnableDownlevelTimewarp         = $false
                    EnableForcedLogoff              = $true
                    EnableLeasing                   = $true
                    EnableMultiChannel              = $true
                    EnableOplocks                   = $true
                    EnableSecuritySignature         = $false
                    EnableSMB1Protocol              = $false
                    EnableSMB2Protocol              = $true
                    EnableStrictNameChecking        = $true
                    EncryptData                     = $false
                    IrpStackSize                    = 15
                    KeepAliveTime                   = 2
                    MaxChannelPerSession            = 32
                    MaxMpxCount                     = 50
                    MaxSessionPerConnection         = 16384
                    MaxThreadsPerQueue              = 20
                    MaxWorkItems                    = 1
                    NullSessionPipes                = ''
                    NullSessionShares               = ''
                    OplockBreakWait                 = 35
                    PendingClientTimeoutInSeconds   = 120
                    RejectUnencryptedAccess         = $true
                    RequireSecuritySignature        = $false
                    ServerHidden                    = $true
                    Smb2CreditsMax                  = 2048
                    Smb2CreditsMin                  = 128
                    SmbServerNameHardeningLevel     = 0
                    TreatHostAsStableStorage        = $false
                    ValidateAliasNotCircular        = $true
                    ValidateShareScope              = $true
                    ValidateShareScopeNotAliased    = $true
                    ValidateTargetName              = $true
                }
            }
        }

        It 'Should return true' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $fullParams = @{
                    IsSingleInstance                = 'Yes'
                    AnnounceComment                 = ''
                    AnnounceServer                  = $false
                    AsynchronousCredits             = 64
                    AuditSmb1Access                 = $false
                    AutoDisconnectTimeout           = 15
                    AutoShareServer                 = $true
                    AutoShareWorkstation            = $true
                    CachedOpenLimit                 = 10
                    DurableHandleV2TimeoutInSeconds = 180
                    EnableAuthenticateUserSharing   = $false
                    EnableDownlevelTimewarp         = $false
                    EnableForcedLogoff              = $true
                    EnableLeasing                   = $true
                    EnableMultiChannel              = $true
                    EnableOplocks                   = $true
                    EnableSecuritySignature         = $false
                    EnableSMB1Protocol              = $false
                    EnableSMB2Protocol              = $true
                    EnableStrictNameChecking        = $true
                    EncryptData                     = $false
                    IrpStackSize                    = 15
                    KeepAliveTime                   = 2
                    MaxChannelPerSession            = 32
                    MaxMpxCount                     = 50
                    MaxSessionPerConnection         = 16384
                    MaxThreadsPerQueue              = 20
                    MaxWorkItems                    = 1
                    NullSessionPipes                = ''
                    NullSessionShares               = ''
                    OplockBreakWait                 = 35
                    PendingClientTimeoutInSeconds   = 120
                    RejectUnencryptedAccess         = $true
                    RequireSecuritySignature        = $false
                    ServerHidden                    = $true
                    Smb2CreditsMax                  = 2048
                    Smb2CreditsMin                  = 128
                    SmbServerNameHardeningLevel     = 0
                    TreatHostAsStableStorage        = $false
                    ValidateAliasNotCircular        = $true
                    ValidateShareScope              = $true
                    ValidateShareScopeNotAliased    = $true
                    ValidateTargetName              = $true
                }

                $TestEnvironmentResult = Test-TargetResource @fullParams
                $TestEnvironmentResult | Should -BeTrue
            }
        }
    }

    Context 'When the SMB Server is not in the desired state' {
        BeforeDiscovery {
            $testCases = @(
                @{
                    smbSetting = 'AnnounceComment'
                    newValue   = 'Test String'
                }
                @{
                    smbSetting = 'AnnounceServer'
                    newValue   = $true
                }
                @{
                    smbSetting = 'AsynchronousCredits'
                    newValue   = 32
                }
                @{
                    smbSetting = 'AuditSmb1Access'
                    newValue   = $true
                }
                @{
                    smbSetting = 'AutoDisconnectTimeout'
                    newValue   = 30
                }
                @{
                    smbSetting = 'AutoShareServer'
                    newValue   = $false
                }
                @{
                    smbSetting = 'AutoShareWorkstation'
                    newValue   = $false
                }
                @{
                    smbSetting = 'CachedOpenLimit'
                    newValue   = 20
                }
                @{
                    smbSetting = 'DurableHandleV2TimeoutInSeconds'
                    newValue   = 360
                }
                @{
                    smbSetting = 'EnableAuthenticateUserSharing'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableDownlevelTimewarp'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableForcedLogoff'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableLeasing'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableMultiChannel'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableOplocks'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableSecuritySignature'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableSMB1Protocol'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableSMB2Protocol'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableStrictNameChecking'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EncryptData'
                    newValue   = $true
                }
                @{
                    smbSetting = 'IrpStackSize'
                    newValue   = 30
                }
                @{
                    smbSetting = 'KeepAliveTime'
                    newValue   = 4
                }
                @{
                    smbSetting = 'MaxChannelPerSession'
                    newValue   = 16
                }
                @{
                    smbSetting = 'MaxMpxCount'
                    newValue   = 25
                }
                @{
                    smbSetting = 'MaxSessionPerConnection'
                    newValue   = 16000
                }
                @{
                    smbSetting = 'MaxThreadsPerQueue'
                    newValue   = 10
                }
                @{
                    smbSetting = 'MaxWorkItems'
                    newValue   = 2
                }
                @{
                    smbSetting = 'NullSessionPipes'
                    newValue   = 'TestPipe'
                }
                @{
                    smbSetting = 'NullSessionShares'
                    newValue   = 'TestShare'
                }
                @{
                    smbSetting = 'OplockBreakWait'
                    newValue   = 60
                }
                @{
                    smbSetting = 'PendingClientTimeoutInSeconds'
                    newValue   = 240
                }
                @{
                    smbSetting = 'RejectUnencryptedAccess'
                    newValue   = $false
                }
                @{
                    smbSetting = 'RequireSecuritySignature'
                    newValue   = $true
                }
                @{
                    smbSetting = 'ServerHidden'
                    newValue   = $false
                }
                @{
                    smbSetting = 'Smb2CreditsMax'
                    newValue   = 1024
                }
                @{
                    smbSetting = 'Smb2CreditsMin'
                    newValue   = 256
                }
                @{
                    smbSetting = 'SmbServerNameHardeningLevel'
                    newValue   = 1
                }
                @{
                    smbSetting = 'TreatHostAsStableStorage'
                    newValue   = $true
                }
                @{
                    smbSetting = 'ValidateAliasNotCircular'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateShareScope'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateShareScopeNotAliased'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateTargetName'
                    newValue   = $false
                }
            )
        }

        BeforeAll {
            Mock -CommandName Get-SmbServerConfiguration {
                return @{
                    AnnounceComment                 = ''
                    AnnounceServer                  = $false
                    AsynchronousCredits             = 64
                    AuditSmb1Access                 = $false
                    AutoDisconnectTimeout           = 15
                    AutoShareServer                 = $true
                    AutoShareWorkstation            = $true
                    CachedOpenLimit                 = 10
                    DurableHandleV2TimeoutInSeconds = 180
                    EnableAuthenticateUserSharing   = $false
                    EnableDownlevelTimewarp         = $false
                    EnableForcedLogoff              = $true
                    EnableLeasing                   = $true
                    EnableMultiChannel              = $true
                    EnableOplocks                   = $true
                    EnableSecuritySignature         = $false
                    EnableSMB1Protocol              = $false
                    EnableSMB2Protocol              = $true
                    EnableStrictNameChecking        = $true
                    EncryptData                     = $false
                    IrpStackSize                    = 15
                    KeepAliveTime                   = 2
                    MaxChannelPerSession            = 32
                    MaxMpxCount                     = 50
                    MaxSessionPerConnection         = 16384
                    MaxThreadsPerQueue              = 20
                    MaxWorkItems                    = 1
                    NullSessionPipes                = ''
                    NullSessionShares               = ''
                    OplockBreakWait                 = 35
                    PendingClientTimeoutInSeconds   = 120
                    RejectUnencryptedAccess         = $true
                    RequireSecuritySignature        = $false
                    ServerHidden                    = $true
                    Smb2CreditsMax                  = 2048
                    Smb2CreditsMin                  = 128
                    SmbServerNameHardeningLevel     = 0
                    TreatHostAsStableStorage        = $false
                    ValidateAliasNotCircular        = $true
                    ValidateShareScope              = $true
                    ValidateShareScopeNotAliased    = $true
                    ValidateTargetName              = $true
                }
            }
        }
        It 'Should return false when <smbSetting> setting changes are required' -TestCases $testCases {
            InModuleScope -Parameters $_ -ScriptBlock {
                Set-StrictMode -Version 1.0

                $caseParams = @{
                    IsSingleInstance = 'Yes'
                    $smbSetting      = $newValue
                }

                $TestEnvironmentResult = Test-TargetResource @caseParams
                $TestEnvironmentResult | Should -BeFalse
            }
        }
    }

    Context 'When Get-SmbServerConfiguration returns AutoDisconnectTimeoutInMinutesV1 and AutoDisconnectTimeoutInSecondsV2' {
        BeforeAll {
            Mock -CommandName Get-SmbServerConfiguration -MockWith {
                return [PSCustomObject] @{
                    AutoDisconnectTimeoutInMinutesV1 = [System.UInt32] 20
                    AutoDisconnectTimeoutInSecondsV2 = [System.UInt32] 900
                }
            }
        }

        It 'Should return $true when AutoDisconnectTimeout is the current minutes' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                Test-TargetResource -IsSingleInstance 'Yes' -AutoDisconnectTimeout 20 | Should -BeTrue
            }
        }

        It 'Should return $false when AutoDisconnectTimeout is not the current minutes' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                Test-TargetResource -IsSingleInstance 'Yes' -AutoDisconnectTimeout 900 | Should -BeFalse
            }
        }
    }
}

Describe 'DSC_SmbServerConfiguration\Set-TargetResource' -Tag 'Set' {
    Context 'When configuration is required' {
        BeforeDiscovery {
            $testCases = @(
                @{
                    smbSetting = 'AnnounceComment'
                    newValue   = 'Test String'
                }
                @{
                    smbSetting = 'AnnounceServer'
                    newValue   = $true
                }
                @{
                    smbSetting = 'AsynchronousCredits'
                    newValue   = 32
                }
                @{
                    smbSetting = 'AuditSmb1Access'
                    newValue   = $true
                }
                @{
                    smbSetting = 'AutoDisconnectTimeout'
                    newValue   = 30
                }
                @{
                    smbSetting = 'AutoShareServer'
                    newValue   = $false
                }
                @{
                    smbSetting = 'AutoShareWorkstation'
                    newValue   = $false
                }
                @{
                    smbSetting = 'CachedOpenLimit'
                    newValue   = 20
                }
                @{
                    smbSetting = 'DurableHandleV2TimeoutInSeconds'
                    newValue   = 360
                }
                @{
                    smbSetting = 'EnableAuthenticateUserSharing'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableDownlevelTimewarp'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableForcedLogoff'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableLeasing'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableMultiChannel'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableOplocks'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableSecuritySignature'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableSMB1Protocol'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableSMB2Protocol'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableStrictNameChecking'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EncryptData'
                    newValue   = $true
                }
                @{
                    smbSetting = 'IrpStackSize'
                    newValue   = 30
                }
                @{
                    smbSetting = 'KeepAliveTime'
                    newValue   = 4
                }
                @{
                    smbSetting = 'MaxChannelPerSession'
                    newValue   = 16
                }
                @{
                    smbSetting = 'MaxMpxCount'
                    newValue   = 25
                }
                @{
                    smbSetting = 'MaxSessionPerConnection'
                    newValue   = 16000
                }
                @{
                    smbSetting = 'MaxThreadsPerQueue'
                    newValue   = 10
                }
                @{
                    smbSetting = 'MaxWorkItems'
                    newValue   = 2
                }
                @{
                    smbSetting = 'NullSessionPipes'
                    newValue   = 'TestPipe'
                }
                @{
                    smbSetting = 'NullSessionShares'
                    newValue   = 'TestShare'
                }
                @{
                    smbSetting = 'OplockBreakWait'
                    newValue   = 60
                }
                @{
                    smbSetting = 'PendingClientTimeoutInSeconds'
                    newValue   = 240
                }
                @{
                    smbSetting = 'RejectUnencryptedAccess'
                    newValue   = $false
                }
                @{
                    smbSetting = 'RequireSecuritySignature'
                    newValue   = $true
                }
                @{
                    smbSetting = 'ServerHidden'
                    newValue   = $false
                }
                @{
                    smbSetting = 'Smb2CreditsMax'
                    newValue   = 1024
                }
                @{
                    smbSetting = 'Smb2CreditsMin'
                    newValue   = 256
                }
                @{
                    smbSetting = 'SmbServerNameHardeningLevel'
                    newValue   = 1
                }
                @{
                    smbSetting = 'TreatHostAsStableStorage'
                    newValue   = $true
                }
                @{
                    smbSetting = 'ValidateAliasNotCircular'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateShareScope'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateShareScopeNotAliased'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateTargetName'
                    newValue   = $false
                }
            )
        }

        BeforeAll {
            Mock -CommandName Get-SmbServerConfiguration {
                return @{
                    AnnounceComment                 = ''
                    AnnounceServer                  = $false
                    AsynchronousCredits             = 64
                    AuditSmb1Access                 = $false
                    AutoDisconnectTimeout           = 15
                    AutoShareServer                 = $true
                    AutoShareWorkstation            = $true
                    CachedOpenLimit                 = 10
                    DurableHandleV2TimeoutInSeconds = 180
                    EnableAuthenticateUserSharing   = $false
                    EnableDownlevelTimewarp         = $false
                    EnableForcedLogoff              = $true
                    EnableLeasing                   = $true
                    EnableMultiChannel              = $true
                    EnableOplocks                   = $true
                    EnableSecuritySignature         = $false
                    EnableSMB1Protocol              = $false
                    EnableSMB2Protocol              = $true
                    EnableStrictNameChecking        = $true
                    EncryptData                     = $false
                    IrpStackSize                    = 15
                    KeepAliveTime                   = 2
                    MaxChannelPerSession            = 32
                    MaxMpxCount                     = 50
                    MaxSessionPerConnection         = 16384
                    MaxThreadsPerQueue              = 20
                    MaxWorkItems                    = 1
                    NullSessionPipes                = ''
                    NullSessionShares               = ''
                    OplockBreakWait                 = 35
                    PendingClientTimeoutInSeconds   = 120
                    RejectUnencryptedAccess         = $true
                    RequireSecuritySignature        = $false
                    ServerHidden                    = $true
                    Smb2CreditsMax                  = 2048
                    Smb2CreditsMin                  = 128
                    SmbServerNameHardeningLevel     = 0
                    TreatHostAsStableStorage        = $false
                    ValidateAliasNotCircular        = $true
                    ValidateShareScope              = $true
                    ValidateShareScopeNotAliased    = $true
                    ValidateTargetName              = $true
                }
            }

            Mock -CommandName Set-SmbServerConfiguration
        }

        It 'Runs the Set-SmbServerConfiguration cmdlet when the <smbSetting> needs to be changed' -TestCases $testCases {
            InModuleScope -Parameters $_ -ScriptBlock {
                Set-StrictMode -Version 1.0

                $caseParams = @{
                    IsSingleInstance = 'Yes'
                    $smbSetting      = $newValue
                }

                Set-TargetResource @caseParams
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -Times 1 -Scope It
        }
    }

    Context 'When Set-SmbServerConfiguration has the parameter AutoDisconnectTimeout' {
        BeforeAll {
            <#
                Stub with the parameters of Windows Server 2022 and earlier, so the
                test does not depend on the operating system it runs on.
            #>
            InModuleScope -ScriptBlock {
                function script:Set-SmbServerConfiguration
                {
                    param
                    (
                        [Parameter()]
                        [System.UInt32]
                        $AutoDisconnectTimeout,

                        [Parameter()]
                        [System.Boolean]
                        $EnableSMB1Protocol,

                        [Parameter()]
                        [System.Management.Automation.SwitchParameter]
                        $Confirm
                    )
                }
            }

            Mock -CommandName Set-SmbServerConfiguration
        }

        AfterAll {
            InModuleScope -ScriptBlock {
                Remove-Item -Path 'function:script:Set-SmbServerConfiguration' -Force
            }
        }

        It 'Should call Set-SmbServerConfiguration with the parameter AutoDisconnectTimeout' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $null = Set-TargetResource -IsSingleInstance 'Yes' -AutoDisconnectTimeout 30 -EnableSMB1Protocol $false
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -ParameterFilter {
                $AutoDisconnectTimeout -eq 30 -and $EnableSMB1Protocol -eq $false
            } -Exactly -Times 1 -Scope It
        }
    }

    Context 'When Set-SmbServerConfiguration has the parameters AutoDisconnectTimeoutInMinutesV1 and AutoDisconnectTimeoutInSecondsV2' {
        BeforeAll {
            <#
                Stub with the parameters of Windows Server 2025, where the name
                AutoDisconnectTimeout is ambiguous between the two parameters.
            #>
            InModuleScope -ScriptBlock {
                function script:Set-SmbServerConfiguration
                {
                    param
                    (
                        [Parameter()]
                        [System.UInt32]
                        $AutoDisconnectTimeoutInMinutesV1,

                        [Parameter()]
                        [System.UInt32]
                        $AutoDisconnectTimeoutInSecondsV2,

                        [Parameter()]
                        [System.Boolean]
                        $EnableSMB1Protocol,

                        [Parameter()]
                        [System.Management.Automation.SwitchParameter]
                        $Confirm
                    )
                }
            }

            Mock -CommandName Set-SmbServerConfiguration
        }

        AfterAll {
            InModuleScope -ScriptBlock {
                Remove-Item -Path 'function:script:Set-SmbServerConfiguration' -Force
            }
        }

        It 'Should call Set-SmbServerConfiguration with the parameter AutoDisconnectTimeoutInMinutesV1' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $null = Set-TargetResource -IsSingleInstance 'Yes' -AutoDisconnectTimeout 30 -EnableSMB1Protocol $false
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -ParameterFilter {
                $AutoDisconnectTimeoutInMinutesV1 -eq 30 -and
                -not $PesterBoundParameters.ContainsKey('AutoDisconnectTimeoutInSecondsV2') -and
                $EnableSMB1Protocol -eq $false
            } -Exactly -Times 1 -Scope It
        }

        It 'Should pass AutoDisconnectTimeout 0 as AutoDisconnectTimeoutInMinutesV1 0' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $null = Set-TargetResource -IsSingleInstance 'Yes' -AutoDisconnectTimeout 0
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -ParameterFilter {
                $PesterBoundParameters.ContainsKey('AutoDisconnectTimeoutInMinutesV1') -and
                $AutoDisconnectTimeoutInMinutesV1 -eq 0 -and
                -not $PesterBoundParameters.ContainsKey('AutoDisconnectTimeoutInSecondsV2')
            } -Exactly -Times 1 -Scope It
        }

        It 'Should not pass an auto disconnect time-out when AutoDisconnectTimeout is not set' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $null = Set-TargetResource -IsSingleInstance 'Yes' -EnableSMB1Protocol $true
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -ParameterFilter {
                -not $PesterBoundParameters.ContainsKey('AutoDisconnectTimeoutInMinutesV1') -and
                -not $PesterBoundParameters.ContainsKey('AutoDisconnectTimeoutInSecondsV2') -and
                $EnableSMB1Protocol -eq $true
            } -Exactly -Times 1 -Scope It
        }
    }

    Context 'When Set-SmbServerConfiguration has both AutoDisconnectTimeout and AutoDisconnectTimeoutInMinutesV1' {
        BeforeAll {
            InModuleScope -ScriptBlock {
                function script:Set-SmbServerConfiguration
                {
                    param
                    (
                        [Parameter()]
                        [System.UInt32]
                        $AutoDisconnectTimeout,

                        [Parameter()]
                        [System.UInt32]
                        $AutoDisconnectTimeoutInMinutesV1,

                        [Parameter()]
                        [System.Management.Automation.SwitchParameter]
                        $Confirm
                    )
                }
            }

            Mock -CommandName Set-SmbServerConfiguration
        }

        AfterAll {
            InModuleScope -ScriptBlock {
                Remove-Item -Path 'function:script:Set-SmbServerConfiguration' -Force
            }
        }

        It 'Should call Set-SmbServerConfiguration with the parameter AutoDisconnectTimeout' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $null = Set-TargetResource -IsSingleInstance 'Yes' -AutoDisconnectTimeout 30
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -ParameterFilter {
                $AutoDisconnectTimeout -eq 30 -and
                -not $PesterBoundParameters.ContainsKey('AutoDisconnectTimeoutInMinutesV1')
            } -Exactly -Times 1 -Scope It
        }
    }
}
