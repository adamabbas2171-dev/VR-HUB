
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Games = @(Get-Content "$Root\games.json" -Raw | ConvertFrom-Json)

$Form = New-Object Windows.Forms.Form
$Form.Text = "VR HUB Ultimate 1.0"
$Form.Size = New-Object Drawing.Size(1000,700)
$Form.StartPosition = "CenterScreen"
$Form.BackColor = [Drawing.Color]::FromArgb(20,22,32)
$Form.ForeColor = [Drawing.Color]::White

$Title = New-Object Windows.Forms.Label
$Title.Text = "VR HUB ULTIMATE"
$Title.Font = New-Object Drawing.Font("Segoe UI",25,[Drawing.FontStyle]::Bold)
$Title.Location = '25,15'
$Title.Size = '600,55'
$Form.Controls.Add($Title)

$Search = New-Object Windows.Forms.TextBox
$Search.Location = '25,90'
$Search.Size = '350,30'
$Form.Controls.Add($Search)

$Category = New-Object Windows.Forms.ComboBox
$Category.Location = '400,90'
$Category.Size = '250,30'
$Category.DropDownStyle = 'DropDownList'
@("All","VRChat","SteamVR Games","Beat Saber","Gorilla Tag","Roblox","Meta PC VR","Meta Quest","Browser VR") | ForEach-Object {
    [void]$Category.Items.Add($_)
}
$Category.SelectedIndex = 0
$Form.Controls.Add($Category)

$List = New-Object Windows.Forms.ListBox
$List.Location = '25,140'
$List.Size = '925,370'
$List.BackColor = [Drawing.Color]::FromArgb(35,38,52)
$List.ForeColor = [Drawing.Color]::White
$List.Font = New-Object Drawing.Font("Segoe UI",11)
$Form.Controls.Add($List)

$Details = New-Object Windows.Forms.Label
$Details.Location = '25,520'
$Details.Size = '900,45'
$Form.Controls.Add($Details)

function Refresh-Games {
    $List.Items.Clear()
    $script:Visible = @($Games | Where-Object {
        ($Category.SelectedItem -eq "All" -or $_.category -eq $Category.SelectedItem) -and
        ($_.name -like "*$($Search.Text)*")
    })
    foreach ($g in $script:Visible) {
        [void]$List.Items.Add("$($g.name) | $($g.platform)")
    }
}

$Search.Add_TextChanged({ Refresh-Games })
$Category.Add_SelectedIndexChanged({ Refresh-Games })

$List.Add_SelectedIndexChanged({
    if ($List.SelectedIndex -ge 0) {
        $g = $script:Visible[$List.SelectedIndex]
        $Details.Text = "$($g.name) - $($g.compatibility)"
    }
})

$Launch = New-Object Windows.Forms.Button
$Launch.Text = "LAUNCH"
$Launch.Location = '25,590'
$Launch.Size = '170,45'
$Launch.Add_Click({
    if ($List.SelectedIndex -ge 0) {
        $g = $script:Visible[$List.SelectedIndex]
        if ($g.launchUri) {
            Start-Process $g.launchUri
        } else {
            Start-Process $g.storeUrl
        }
    }
})
$Form.Controls.Add($Launch)

$Install = New-Object Windows.Forms.Button
$Install.Text = "INSTALL / STORE"
$Install.Location = '215,590'
$Install.Size = '190,45'
$Install.Add_Click({
    if ($List.SelectedIndex -ge 0) {
        Start-Process $script:Visible[$List.SelectedIndex].storeUrl
    }
})
$Form.Controls.Add($Install)

$Meta = New-Object Windows.Forms.Button
$Meta.Text = "META GAMES"
$Meta.Location = '430,590'
$Meta.Size = '170,45'
$Meta.Add_Click({
    Start-Process "https://www.meta.com/experiences/"
})
$Form.Controls.Add($Meta)

Refresh-Games
[void]$Form.ShowDialog()
