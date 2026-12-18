param([switch]$Verify, [switch]$VerifyLive)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

trap {
    if (!$Verify) {
        [void][Windows.MessageBox]::Show("LinkCheck konnte nicht gestartet werden.`n`n$($_.Exception.Message)", 'LinkCheck')
    }
    throw $_
}

[xml]$layout = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="LinkCheck" Width="1020" Height="740" MinWidth="870" MinHeight="660"
        WindowStartupLocation="CenterScreen" Background="#111113"
        Foreground="#F4F4F5" FontFamily="Segoe UI" FontSize="13"
        UseLayoutRounding="True">
    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="Background" Value="#34343A"/>
            <Setter Property="Foreground" Value="#F5F5F7"/>
            <Setter Property="Padding" Value="15,9"/><Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Surface" Background="{TemplateBinding Background}" CornerRadius="10" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Surface" Property="Opacity" Value="0.8"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="Surface" Property="Opacity" Value="0.4"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="TextBox">
            <Setter Property="Background" Value="#19191C"/>
            <Setter Property="Foreground" Value="#F4F4F5"/>
            <Setter Property="CaretBrush" Value="#F4F4F5"/>
            <Setter Property="BorderBrush" Value="#424247"/>
            <Setter Property="Padding" Value="8,5"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TextBox">
                        <Border x:Name="InputBorder" Background="{TemplateBinding Background}"
                                BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" CornerRadius="9">
                            <ScrollViewer x:Name="PART_ContentHost" Margin="{TemplateBinding Padding}"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsKeyboardFocused" Value="True">
                                <Setter TargetName="InputBorder" Property="BorderBrush" Value="#4E9BFF"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="InputBorder" Property="Opacity" Value="0.45"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="CheckBox">
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="CheckBox">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="Auto"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>
                            <Border x:Name="Box" Width="18" Height="18" CornerRadius="5" Margin="0,0,9,0"
                                    BorderBrush="#777780" BorderThickness="1.5" Background="#202024" VerticalAlignment="Center">
                                <Path x:Name="Tick" Data="M 3,8 L 7,12 L 14,4" Visibility="Collapsed"
                                      Stroke="White" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"
                                      HorizontalAlignment="Center" VerticalAlignment="Center"/>
                            </Border>
                            <ContentPresenter Grid.Column="1" VerticalAlignment="Center"/>
                        </Grid>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="Box" Property="Background" Value="#0A84FF"/>
                                <Setter TargetName="Box" Property="BorderBrush" Value="#0A84FF"/>
                                <Setter TargetName="Tick" Property="Visibility" Value="Visible"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="Box" Property="Opacity" Value="0.45"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style x:Key="Muted" TargetType="TextBlock">
            <Setter Property="Foreground" Value="#ADADB5"/>
            <Setter Property="TextWrapping" Value="Wrap"/>
        </Style>
    </Window.Resources>
    <Grid Margin="28,22,28,21">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Orientation="Horizontal" Margin="0,0,0,24">
            <Border Width="55" Height="55" CornerRadius="15" VerticalAlignment="Center" Margin="0,0,15,0">
                <Border.Background>
                    <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
                        <GradientStop Color="#66B9FF" Offset="0"/>
                        <GradientStop Color="#1769E8" Offset="1"/>
                    </LinearGradientBrush>
                </Border.Background>
                <Viewbox Margin="13">
                    <Path Data="M 0,14 L 7,14 L 12,5 L 19,25 L 24,14 L 32,14"
                          Stroke="White" StrokeThickness="2.7" StrokeLineJoin="Round"
                          StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
                </Viewbox>
            </Border>
            <StackPanel VerticalAlignment="Center">
                <TextBlock Text="LinkCheck" FontWeight="SemiBold" FontSize="35" Foreground="#F5F5F7"/>
                <TextBlock Text="Verbindungscheck für Gaming &amp; Streaming" Style="{StaticResource Muted}" FontSize="14"/>
            </StackPanel>
        </StackPanel>
        <Grid Grid.Row="1">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="1.45*"/>
                <ColumnDefinition Width="16"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <Border Background="#202024" BorderBrush="#35353A" BorderThickness="1" CornerRadius="22" Padding="23">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    <DockPanel>
                        <Button x:Name="ImportGames" DockPanel.Dock="Right" Content="Steam importieren"/>
                        <TextBlock Text="Spiele-Ping" FontSize="22" FontWeight="SemiBold" VerticalAlignment="Center"/>
                    </DockPanel>
                    <TextBlock Grid.Row="1" Margin="0,9,0,10" Text="Wähle Spiele aus. LinkCheck ermittelt das Messziel automatisch." Style="{StaticResource Muted}"/>
                    <Grid Grid.Row="2" Margin="0,0,0,10">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="Auto"/>
                        </Grid.ColumnDefinitions>
                        <StackPanel>
                            <Label Content="Spiele suchen" Target="{Binding ElementName=GameSearch}" Foreground="#ADADB5" Padding="0,0,0,3"/>
                            <TextBox x:Name="GameSearch" AutomationProperties.Name="Spiele suchen"/>
                        </StackPanel>
                        <Button Grid.Column="1" x:Name="SortGames" Content="Name A–Z" Margin="8,0,0,0"
                                VerticalAlignment="Bottom" ToolTip="Sortierreihenfolge umkehren"/>
                    </Grid>
                    <ScrollViewer Grid.Row="3" x:Name="GameScroll" VerticalScrollBarVisibility="Auto">
                        <StackPanel x:Name="GameList"/>
                    </ScrollViewer>
                    <StackPanel Grid.Row="4" Margin="0,10,0,12">
                        <TextBlock x:Name="EditorTitle" Text="Spiel hinzufügen" FontWeight="SemiBold" Margin="0,0,0,5"/>
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <StackPanel Margin="0,0,6,0">
                                <TextBlock Text="Spielname" Style="{StaticResource Muted}" Margin="0,0,0,3"/>
                                <TextBox x:Name="GameName" AutomationProperties.Name="Spielname" MaxLength="100"/>
                            </StackPanel>
                            <StackPanel Grid.Column="1" Margin="0,0,6,0">
                                <TextBlock Text="Eigenes Ping-Ziel (optional)" Style="{StaticResource Muted}" Margin="0,0,0,3"/>
                                <TextBox x:Name="GameHost" AutomationProperties.Name="Server-Hostname oder IP" MaxLength="253"/>
                            </StackPanel>
                            <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Bottom">
                                <Button x:Name="SaveGame" Content="Speichern" Padding="9,7"/>
                                <Button x:Name="CancelEdit" Content="×" ToolTip="Bearbeitung abbrechen" Visibility="Collapsed" Padding="8,7" Margin="5,0,0,0"/>
                            </StackPanel>
                        </Grid>
                    </StackPanel>
                    <Button Grid.Row="5" x:Name="StartPing" Content="Auswahl testen" Background="#0967DA" Foreground="#FFFFFF" FontWeight="Bold"/>
                </Grid>
            </Border>
            <Border Grid.Column="2" Background="#202024" BorderBrush="#35353A" BorderThickness="1" CornerRadius="22" Padding="23">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    <TextBlock Text="Streaming-Check" FontSize="22" FontWeight="SemiBold"/>
                    <TextBlock Grid.Row="1" Margin="0,9,0,12" Text="Drei Upload-Messungen zu Cloudflare. Bis zu 25 MB Testdaten." Style="{StaticResource Muted}"/>
                    <Border Grid.Row="2" Margin="0,0,0,16" Padding="17,15" CornerRadius="15" Background="#29292E" BorderBrush="#3B3B42" BorderThickness="1">
                    <StackPanel>
                        <TextBlock Text="EMPFOHLENE VIDEOBITRATE" FontSize="11" Foreground="#ADADB5" FontWeight="SemiBold" Margin="0,0,0,5"/>
                        <TextBlock x:Name="UploadValue" Text="–" FontSize="36" Foreground="#92CAFF" FontWeight="SemiBold"/>
                        <TextBlock x:Name="UploadDetail" Text="OBS-Videobitrate · nach dem Upload-Test" Style="{StaticResource Muted}"/>
                    </StackPanel>
                    </Border>
                    <StackPanel Grid.Row="3" x:Name="Profiles"/>
                    <TextBlock Grid.Row="4" Text="Eingeplant: 1.500 kbit/s für Spiel und Voice-Chat, 160 kbit/s für Stream-Audio und 20 % Puffer." Style="{StaticResource Muted}" Margin="0,8,0,10"/>
                    <Button Grid.Row="5" x:Name="StartUpload" Content="Upload testen" Background="#0967DA" Foreground="#FFFFFF" FontWeight="Bold"/>
                </Grid>
            </Border>
        </Grid>
        <Border Grid.Row="2" Background="#202024" CornerRadius="11" Padding="12,8" Margin="0,12,0,0">
            <DockPanel>
                <ProgressBar x:Name="WorkProgress" Width="80" Height="4" IsIndeterminate="True" Foreground="#4E9BFF"
                             Visibility="Collapsed" DockPanel.Dock="Right" VerticalAlignment="Center"/>
                <TextBlock x:Name="StatusLine" Text="Bereit" Style="{StaticResource Muted}"/>
            </DockPanel>
        </Border>
    </Grid>
</Window>
"@
$window = [Windows.Markup.XamlReader]::Load([System.Xml.XmlNodeReader]::new($layout))
foreach ($name in @('ImportGames','GameSearch','SortGames','GameScroll','GameList','EditorTitle','GameName','GameHost','SaveGame','CancelEdit','StartPing','UploadValue','UploadDetail','Profiles','StartUpload','StatusLine','WorkProgress')) {
    Set-Variable -Name $name -Value $window.FindName($name)
}

function Brush([string]$Color) {
    return [Windows.Media.BrushConverter]::new().ConvertFromString($Color)
}

$script:games = @()
$script:selected = @{}
$script:results = @{}
$script:editing = $null
$script:job = $null
$config = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'LinkCheck\games.json'
if (Test-Path -LiteralPath $config) {
    try {
        $loadedGames = Get-Content -LiteralPath $config -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($null -ne $loadedGames) { $script:games = @($loadedGames) }
    } catch {
        [void][Windows.MessageBox]::Show("Spieleliste konnte nicht geladen werden: $($_.Exception.Message)", 'LinkCheck')
        return
    }
}

function Save-Games($NewGames) {
    $directory = Split-Path -Parent $config
    $pending = "$config.tmp"
    try {
        [void][IO.Directory]::CreateDirectory($directory)
        ConvertTo-Json -InputObject @($NewGames) | Set-Content -LiteralPath $pending -Encoding UTF8
        if ([IO.File]::Exists($config)) { [IO.File]::Replace($pending, $config, [NullString]::Value) }
        else { [IO.File]::Move($pending, $config) }
        $script:games = @($NewGames)
        return $true
    } catch {
        $StatusLine.Text = "Speichern fehlgeschlagen: $($_.Exception.Message)"
        return $false
    }
}

function Reset-Editor {
    $script:editing = $null
    $GameName.Clear()
    $GameHost.Clear()
    $EditorTitle.Text = 'Spiel hinzufügen'
    $CancelEdit.Visibility = 'Collapsed'
}

$script:descendingNames = $false

function Render-Games {
    $GameList.Children.Clear()
    $query = $GameSearch.Text -replace '\s', ''
    $visibleGames = @($script:games | Where-Object {
        ($_.name -replace '\s', '').IndexOf($query, [StringComparison]::CurrentCultureIgnoreCase) -ge 0
    } | Sort-Object -Property name -Descending:$script:descendingNames)
    if (!$visibleGames.Count) {
        $empty = [Windows.Controls.TextBlock]::new()
        $empty.Text = if ($script:games.Count) { 'Keine Spiele gefunden.' }
                      else { 'Die Spieleliste ist leer. Importiere deine Steam-Spiele oder füge ein Spiel hinzu.' }
        $empty.Foreground = Brush '#ADADB5'
        $empty.TextWrapping = 'Wrap'
        $empty.Margin = '0,14,0,0'
        [void]$GameList.Children.Add($empty)
    }
    foreach ($game in $visibleGames) {
        $row = [Windows.Controls.Border]::new()
        $row.Background = Brush '#28282D'
        $row.Padding = '11,8'
        $row.Margin = '0,0,3,6'
        $row.CornerRadius = '11'
        $content = [Windows.Controls.DockPanel]::new()
        $row.Child = $content
        $controls = [Windows.Controls.StackPanel]::new()
        $controls.Orientation = 'Horizontal'
        $controls.VerticalAlignment = 'Center'
        [Windows.Controls.DockPanel]::SetDock($controls, 'Right')
        [void]$content.Children.Add($controls)
        foreach ($action in @('Ping testen','Bearbeiten','Entfernen')) {
            $button = [Windows.Controls.Button]::new()
            $button.Content = if ($action -eq 'Entfernen') { '×' } else { $action }
            $button.ToolTip = $action
            $button.Padding = '9,5'
            $button.Margin = '4,0,0,0'
            if ($action -eq 'Ping testen') {
                $button.Background = Brush '#0967DA'
                $button.Foreground = Brush '#FFFFFF'
            }
            $button.Tag = @{ Game = $game; Action = $action }
            $button.IsEnabled = !$script:job
            $button.Add_Click({
                param($sender, $eventArgs)
                $item = $sender.Tag.Game
                if ($sender.Tag.Action -eq 'Ping testen') {
                    Start-PingTest @($item)
                } elseif ($sender.Tag.Action -eq 'Bearbeiten') {
                    $script:editing = $item.id
                    $GameName.Text = $item.name
                    $GameHost.Text = $item.host
                    $EditorTitle.Text = 'Spiel bearbeiten'
                    $CancelEdit.Visibility = 'Visible'
                    [void]$GameHost.Focus()
                } elseif ([Windows.MessageBox]::Show($window, "$($item.name) aus der Spieleliste entfernen?", 'LinkCheck', 'YesNo') -eq 'Yes') {
                    $remaining = @($script:games | Where-Object id -ne $item.id)
                    if (Save-Games $remaining) {
                        $script:selected.Remove($item.id)
                        $script:results.Remove($item.id)
                        if ($script:editing -eq $item.id) { Reset-Editor }
                        Render-Games
                    }
                }
            })
            [void]$controls.Children.Add($button)
        }

        $check = [Windows.Controls.CheckBox]::new()
        $check.VerticalContentAlignment = 'Center'
        $check.Foreground = Brush '#F4F4F5'
        $check.Tag = $game.id
        $check.IsEnabled = !$script:job
        $check.IsChecked = [bool]$script:selected[$game.id]
        $check.Add_Checked({ param($sender, $eventArgs) $script:selected[$sender.Tag] = $true })
        $check.Add_Unchecked({ param($sender, $eventArgs) $script:selected.Remove($sender.Tag) })
        $caption = [Windows.Controls.StackPanel]::new()
        $caption.Margin = '4,0,0,0'
        $title = [Windows.Controls.TextBlock]::new()
        $title.Text = $game.name
        $title.TextTrimming = 'CharacterEllipsis'
        $title.ToolTip = $game.name
        $title.FontWeight = 'SemiBold'
        [void]$caption.Children.Add($title)
        $detail = [Windows.Controls.TextBlock]::new()
        $detail.FontSize = 12
        $detail.Foreground = Brush '#ADADB5'
        $detail.Text = if ($script:results.ContainsKey($game.id)) { $script:results[$game.id] }
                       elseif ($game.host) { $game.host }
                       elseif (($game.name -replace '\s', '') -eq 'RobRun') { 'Letzten Spielserver automatisch prüfen' }
                       else { 'Allgemeiner Verbindungstest' }
        $detail.TextWrapping = 'Wrap'
        $detail.ToolTip = $detail.Text
        [void]$caption.Children.Add($detail)
        $check.Content = $caption
        [void]$content.Children.Add($check)
        [void]$GameList.Children.Add($row)
    }
}

$GameSearch.Add_TextChanged({
    Render-Games
    $GameScroll.ScrollToTop()
})
$SortGames.Add_Click({
    $script:descendingNames = !$script:descendingNames
    $SortGames.Content = if ($script:descendingNames) { 'Name Z–A' } else { 'Name A–Z' }
    Render-Games
    $GameScroll.ScrollToTop()
})

function Render-Profiles($Minimum) {
    $Profiles.Children.Clear()
    $options = @(
        @{ Name = 'Full HD 1080p · 60 FPS'; Bitrate = 6000 },
        @{ Name = 'Full HD 1080p · 30 FPS'; Bitrate = 4500 },
        @{ Name = 'HD 720p · 30 FPS'; Bitrate = 3000 }
    )
    $budget = $null
    if ($null -ne $Minimum) {
        # Keep a share of the weakest sample free for upload fluctuations.
        $budget = [int][Math]::Max(0, [Math]::Floor(($Minimum * 1000 * 0.8 - 1500 - 160) / 100) * 100)
        $best = $options | Where-Object { $_.Bitrate -le $budget } | Select-Object -First 1
        if ($best) {
            $UploadValue.Text = '{0:N0} kbit/s' -f $best.Bitrate
            $UploadDetail.Text = "OBS-Videobitrate · $($best.Name)"
        } elseif ($budget -ge 1500) {
            $UploadValue.Text = '{0:N0} kbit/s' -f $budget
            $UploadDetail.Text = 'OBS-Videobitrate · versuche 540p bei 30 FPS'
        } else {
            $UploadValue.Text = '–'
            $UploadDetail.Text = 'Upload für die getesteten Streaming-Profile zu knapp'
        }
        $summary = [Windows.Controls.TextBlock]::new()
        $summary.Text = 'Schwächster Upload: {0:0.0} Mbit/s · Video-Budget: {1:N0} kbit/s' -f $Minimum, $budget
        $summary.TextWrapping = 'Wrap'
        $summary.Foreground = Brush '#ADADB5'
        $summary.Margin = '0,0,0,10'
        [void]$Profiles.Children.Add($summary)
    }
    foreach ($option in $options) {
        $line = [Windows.Controls.TextBlock]::new()
        $verdict = if ($null -eq $budget) { '' }
                   elseif ($budget -ge $option.Bitrate) { ' · im Budget' }
                   else { ' · zu knapp' }
        $line.Text = '{0} · {1:N0} kbit/s{2}' -f $option.Name, $option.Bitrate, $verdict
        $line.Foreground = if ($null -eq $budget) { Brush '#ADADB5' }
                           elseif ($budget -ge $option.Bitrate) { Brush '#79DAB1' } else { Brush '#FFBC75' }
        $line.TextWrapping = 'Wrap'
        $line.Margin = '0,0,0,6'
        [void]$Profiles.Children.Add($line)
    }
}
$SaveGame.Add_Click({
    $title = $GameName.Text.Trim()
    $hostName = $GameHost.Text.Trim()
    if (!$title -or ($hostName -and ([Uri]::CheckHostName($hostName) -eq 'Unknown' -or $hostName.Contains('[')))) {
        $StatusLine.Text = 'Gib einen Spielnamen ein. Falls du die Adresse kennst, trage sie ohne Port ein.'
        return
    }
    $id = if ($script:editing) { $script:editing } else { [guid]::NewGuid().ToString() }
    $updated = @($script:games | Where-Object id -ne $id)
    $updated += [pscustomobject]@{ id = $id; name = $title; host = $hostName }
    if (Save-Games $updated) {
        $script:selected[$id] = $true
        $script:results.Remove($id)
        Reset-Editor
        Render-Games
        $StatusLine.Text = "$title gespeichert und ausgewählt."
    }
})
$CancelEdit.Add_Click({ Reset-Editor })

function Find-SteamRoots {
    $paths = @(
        (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
        (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam' -ErrorAction SilentlyContinue).InstallPath
        (Get-ItemProperty 'HKLM:\SOFTWARE\Valve\Steam' -ErrorAction SilentlyContinue).InstallPath
        (Join-Path ${env:ProgramFiles(x86)} 'Steam')
    )
    $paths | Where-Object { $_ -and (Test-Path -LiteralPath (Join-Path $_ 'steamapps') -PathType Container) } |
        ForEach-Object { (Resolve-Path -LiteralPath $_).ProviderPath } | Sort-Object -Unique
}

function Find-SteamGames([string[]]$Roots) {
    $libraries = @($Roots)
    foreach ($root in $Roots) {
        $index = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (!(Test-Path -LiteralPath $index)) { continue }
        $vdf = Get-Content -LiteralPath $index -Raw -Encoding UTF8
        foreach ($match in [regex]::Matches($vdf, '(?m)^\s*"path"\s+"([^"]+)"')) {
            $libraries += $match.Groups[1].Value.Replace('\\','\')
        }
    }
    $known = @{}
    foreach ($game in $script:games) { $known[$game.name] = $true }
    foreach ($library in ($libraries | Sort-Object -Unique)) {
        $apps = Join-Path $library 'steamapps'
        foreach ($manifest in (Get-ChildItem -LiteralPath $apps -Filter 'appmanifest_*.acf' -File -ErrorAction SilentlyContinue)) {
            $acf = Get-Content -LiteralPath $manifest.FullName -Raw -Encoding UTF8
            $match = [regex]::Match($acf, '(?m)^\s*"name"\s+"((?:\\.|[^"\\])+)"')
            if (!$match.Success) { continue }
            $title = $match.Groups[1].Value.Replace('\"','"')
            if ($known.ContainsKey($title)) { continue }
            $known[$title] = $true
            [pscustomobject]@{ id = [guid]::NewGuid().ToString(); name = $title; host = '' }
        }
    }
}

$ImportGames.Add_Click({
    try {
        $roots = @(Find-SteamRoots)
        if (!$roots.Count) {
            $StatusLine.Text = 'Steam-Installation wurde nicht gefunden. Spiele lassen sich manuell hinzufügen.'
            return
        }
        $newGames = @(Find-SteamGames $roots)
        if (!$newGames.Count) { $StatusLine.Text = 'Keine neuen installierten Steam-Spiele gefunden.'; return }
        if (Save-Games ($script:games + $newGames)) {
            Render-Games
            $StatusLine.Text = "$($newGames.Count) Spiele importiert. Wähle die Spiele aus, die du testen möchtest."
        }
    } catch {
        $StatusLine.Text = "Steam-Import fehlgeschlagen: $($_.Exception.Message)"
    }
})
function Set-Busy([bool]$Busy) {
    $WorkProgress.Visibility = if ($Busy) { 'Visible' } else { 'Collapsed' }
    foreach ($control in @($StartPing,$StartUpload,$ImportGames,$SaveGame,$CancelEdit,$GameName,$GameHost)) {
        $control.IsEnabled = !$Busy
    }
    Render-Games
}

$worker = Join-Path $PSScriptRoot 'LinkCheck.Worker.ps1'
function Format-Ping($Measurement) {
    if ($Measurement.Error) { return "Messfehler: $($Measurement.Error)" }
    if (!$Measurement.Replies) { return 'Keine Ping-Antwort (0/8)' }
    $jitter = if ($null -eq $Measurement.Jitter) { '–' } else { '{0:0.#} ms' -f $Measurement.Jitter }
    'Ø {0:0.#} ms · Jitter {1} · {2}/8 Antworten' -f $Measurement.Average, $jitter, $Measurement.Replies
}
$timer = [Windows.Threading.DispatcherTimer]::new()
$timer.Interval = [TimeSpan]::FromMilliseconds(250)
$timer.Add_Tick({
    try {
        if ($script:job.State -notin @('Completed','Failed','Stopped')) { return }
        $timer.Stop()
        $output = @(Receive-Job -Job $script:job -ErrorAction Stop)
        if ($script:mode -eq 'Ping') {
            foreach ($result in $output) {
                $lines = @()
                if ($result.GamePing) {
                    $label = if ($result.Source -eq 'RobRun') { 'Letzter ROB-RUN-Server' }
                             else { $result.Target }
                    $lines += "$label · $(Format-Ping $result.GamePing)"
                } elseif ($result.Source -eq 'RobRun') {
                    $lines += 'Noch kein ROB-RUN-Spielserver im Spielprotokoll'
                }
                if ($result.ReferencePing) {
                    $lines += "Allgemeiner Internet-Ping · $(Format-Ping $result.ReferencePing)"
                }
                $script:results[$result.Id] = $lines -join [Environment]::NewLine
            }
            $StatusLine.Text = "Ping-Test abgeschlossen · $($output.Count) Spiele"
        } else {
            if (!$output.Count) { throw 'Keine Messwerte empfangen.' }

            Render-Profiles $output[0].Minimum
            $StatusLine.Text = 'Upload-Test abgeschlossen.'
        }
    } catch {
        $StatusLine.Text = "Test fehlgeschlagen: $($_.Exception.GetBaseException().Message)"
        if ($script:mode -eq 'Upload') { $UploadDetail.Text = 'Keine Upload-Messung verfügbar' }
    } finally {
        if (!$timer.IsEnabled -and $script:job) {
            Remove-Job -Job $script:job -Force
            $script:job = $null
            Set-Busy $false
        }
    }
})

function Start-Test([string]$Mode) {
    try {
        $script:mode = $Mode
        $script:job = Start-Job -FilePath $worker -ArgumentList @($Mode, $script:targets)
        Set-Busy $true
        $timer.Start()
    } catch {
        $StatusLine.Text = "Test konnte nicht gestartet werden: $($_.Exception.Message)"
    }
}

function Start-PingTest([object[]]$Games) {
    if ($script:job) { return }
    if (!$Games.Count) {
        $StatusLine.Text = 'Wähle mindestens ein Spiel.'
        return
    }
    $script:targets = $Games
    foreach ($game in $Games) { $script:results.Remove($game.id) }
    $StatusLine.Text = if ($Games.Count -eq 1) { "Ping läuft · $($Games[0].name)" }
                       else { "Ping läuft · $($Games.Count) Spiele nacheinander" }
    Start-Test 'Ping'
}

$StartPing.Add_Click({
    Start-PingTest @($script:games | Where-Object { $script:selected[$_.id] })
})
$StartUpload.Add_Click({
    $script:targets = @()
    $UploadValue.Text = '–'
    $UploadDetail.Text = 'Upload läuft …'
    Render-Profiles $null
    $StatusLine.Text = 'Upload-Test läuft. Die Verbindung wird kurz ausgelastet.'
    Start-Test 'Upload'
})
$window.Add_Closed({
    $timer.Stop()
    if ($script:job) { Remove-Job -Job $script:job -Force }
})

Render-Games
Render-Profiles $null
if ($Verify) {
    $expectedTitle = "Spiel hinzuf" + [char]0xFC + "gen"
    if ($EditorTitle.Text -cne $expectedTitle -or $UploadValue.Text -cne [string][char]0x2013 -or
        !$Profiles.Children[0].Text.Contains([char]0x00B7)) {
        throw "Unexpected character encoding in the interface."
    }
    $savedGames = @($script:games)
    $script:games = if ($savedGames.Count -ge 20) { $savedGames } else {
        @(1..24 | ForEach-Object { [pscustomobject]@{ id = "layout-$_"; name = "Spiel $_"; host = '' } })
    }
    Render-Games
    $window.Width = $window.MinWidth
    $window.Height = $window.MinHeight
    $window.ShowActivated = $false
    $window.ShowInTaskbar = $false
    $window.Opacity = 0
    $window.Show()
    $window.UpdateLayout()
    if (!$GameSearch.IsVisible -or $GameSearch.ActualHeight -lt 20 -or $GameSearch.ActualWidth -lt 100 -or
        $GameScroll.ViewportHeight -lt 100 -or $GameScroll.ScrollableHeight -le 0) {
        throw 'Search and scrolling layout failed.'
    }
    $wheel = [Windows.Input.MouseWheelEventArgs]::new([Windows.Input.Mouse]::PrimaryDevice, 0, -120)
    $wheel.RoutedEvent = [Windows.UIElement]::MouseWheelEvent
    $GameScroll.RaiseEvent($wheel)
    $window.UpdateLayout()
    if ($GameScroll.VerticalOffset -le 0) { throw 'Mouse wheel did not scroll the game list.' }
    $GameScroll.ScrollToEnd()
    $window.UpdateLayout()
    if ($GameScroll.VerticalOffset -lt ($GameScroll.ScrollableHeight - 1)) { throw 'End of list is unreachable.' }
    $GameSearch.Text = $script:games[0].name
    $window.UpdateLayout()
    if ($GameScroll.VerticalOffset -ne 0) { throw 'Search did not return to top of list.' }
    $GameSearch.Clear()
    'Suche sichtbar. Mausrad und Listenende geprüft.'

    $script:games = @(
        [pscustomobject]@{ id = "smoke-test"; name = "Testspiel"; host = "127.0.0.1" },
        [pscustomobject]@{ id = "import-test"; name = "Importiertes Spiel"; host = "" }
    )
    Render-Games
    $row = $GameList.Children[1].Child
    $editor = $row.Children[0].Children[1]
    $editor.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
    if ($GameHost.Text -ne "127.0.0.1") { throw "Host-Editor nicht geöffnet." }
    if (!$GameList.Children[0].Child.Children[1].IsEnabled) { throw 'Automatic test cannot be selected.' }
    $row.Children[1].IsChecked = $true
    if (!$script:selected["smoke-test"]) { throw "Spieleauswahl fehlgeschlagen." }
    $script:results["smoke-test"] = "127.0.0.1 · Ø 22 ms · Jitter 2 ms · 8/8 Antworten"
    Render-Games
    $GameSearch.Text = 'IMPORT'
    if ($GameList.Children.Count -ne 1 -or $GameList.Children[0].Child.Children[1].Tag -ne 'import-test' -or
        !$script:selected['smoke-test']) {
        throw 'Search or selection preservation failed.'
    }
    $GameSearch.Text = 'does not exist'
    if ($GameList.Children[0].Text -ne 'Keine Spiele gefunden.') { throw 'Empty search state failed.' }
    $GameSearch.Clear()
    $SortGames.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
    if ($GameList.Children[0].Child.Children[1].Tag -ne 'smoke-test') { throw 'Descending sort failed.' }
    $SortGames.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
    if ($GameList.Children[0].Child.Children[1].Tag -ne 'import-test') { throw 'Ascending sort failed.' }
    Render-Profiles 14.61
    if ($UploadValue.Text -ne ('{0:N0} kbit/s' -f 6000)) { throw "Full HD recommendation failed." }
    Render-Profiles 6
    if ($UploadValue.Text -ne ('{0:N0} kbit/s' -f 3000)) { throw "HD recommendation failed." }
    Render-Profiles 4
    if ($UploadValue.Text -ne ('{0:N0} kbit/s' -f 1500)) { throw "Fallback recommendation failed." }
    Render-Profiles 2
    if ($UploadValue.Text -ne [string][char]0x2013) { throw "Low upload handling failed." }
    $config = Join-Path ([IO.Path]::GetTempPath()) ("LinkCheck-verify-" + [guid]::NewGuid() + ".json")
    try {
        Reset-Editor
        $GameName.Text = "Manuell hinzugef" + [char]0xFC + "gt"
        $SaveGame.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
        if (!(Test-Path -LiteralPath $config)) { throw $StatusLine.Text }
        $roots = @(Find-SteamRoots)
        if ($roots.Count) {
            $titles = @(Find-SteamGames $roots | ForEach-Object name)
            if ($titles.Count) {
                $ImportGames.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
                $saved = @(Get-Content -LiteralPath $config -Raw -Encoding UTF8 | ConvertFrom-Json)
                foreach ($title in $titles) {
                    if ($saved.name -notcontains $title) { throw $StatusLine.Text }
                }
                if ($saved.name -contains 'ROB RUN') { 'Steam: ROB RUN importiert und gespeichert.' }
            }
        }
    } finally {
        [IO.File]::Delete($config)
        [IO.File]::Delete("$config.tmp")
    }
    if ($VerifyLive) {
        function Wait-ForTest {
            $frame = [Windows.Threading.DispatcherFrame]::new()
            $deadline = [Diagnostics.Stopwatch]::StartNew()
            $poll = [Windows.Threading.DispatcherTimer]::new()
            $poll.Interval = [TimeSpan]::FromMilliseconds(100)
            $poll.Add_Tick({
                if (!$timer.IsEnabled -or $deadline.Elapsed.TotalSeconds -ge 50) { $frame.Continue = $false }
            }.GetNewClosure())
            $poll.Start()
            try { [Windows.Threading.Dispatcher]::PushFrame($frame) }
            finally { $poll.Stop() }
            if ($script:job) { throw 'Network test did not complete.' }
        }
        $testGame = $savedGames | Where-Object name -eq 'ROB RUN' | Select-Object -First 1
        if (!$testGame) { $testGame = $script:games | Where-Object id -eq 'smoke-test' }
        $secondGame = [pscustomobject]@{ id = 'second-ping'; name = 'Zweiter Ping'; host = '127.0.0.1' }
        $script:games = @($testGame, $secondGame)
        $script:selected.Clear()
        Render-Games
        $pingButton = $GameList.Children[0].Child.Children[0].Children[0]
        if ($pingButton.Content -ne 'Ping testen' -or !$pingButton.IsVisible) { throw 'Individual Ping button is missing.' }
        $pingButton.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
        if (!$script:job -or $script:targets.Count -ne 1 -or $script:targets[0].id -ne $testGame.id) {
            throw 'Individual Ping did not start for the intended game.'
        }
        Wait-ForTest
        if ($script:results[$testGame.id] -notmatch '[1-8]/8 Antworten' -or $script:selected.Count) {
            throw 'Individual Ping result missing or selection changed.'
        }
        $script:selected[$testGame.id] = $true
        $script:selected[$secondGame.id] = $true
        $GameSearch.Text = $secondGame.name
        $StartPing.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
        if (!$script:job -or $script:targets.Count -ne 2) { throw 'Multi-game Ping did not start.' }
        Wait-ForTest
        if ($script:results[$testGame.id] -notmatch '[1-8]/8 Antworten' -or
            $script:results[$secondGame.id] -notmatch '[1-8]/8 Antworten') {
            throw 'Multi-game Ping result missing.'
        }
        "Einzel-Ping ($($testGame.name)) und Ping für zwei ausgewählte Spiele geprüft."
        $StartUpload.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
        if (!$script:job -or $script:mode -ne 'Upload') { throw 'Upload did not start.' }
        Wait-ForTest
        if ($StatusLine.Text -ne 'Upload-Test abgeschlossen.' -or $Profiles.Children.Count -ne 4) {
            throw $StatusLine.Text
        }
        'Upload-Test über die Oberfläche geprüft.'
    }
    $window.Close()
    'Oberfläche geladen.'
    return
}
[void]$window.ShowDialog()


