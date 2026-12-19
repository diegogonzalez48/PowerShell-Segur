# Captura.ps1 — desa la imatge d'una finestra WPF en un PNG. Només per a les proves i les imatges del curs.
function Save-Finestra {
    param([Parameter(Mandatory)][System.Windows.Window]$Finestra, [Parameter(Mandatory)][string]$Cami)
    $contingut = [System.Windows.Media.VisualTreeHelper]::GetChild($Finestra, 0)
    $dibuix = New-Object System.Windows.Media.DrawingVisual
    $rect = New-Object System.Windows.Rect 0, 0, $contingut.ActualWidth, $contingut.ActualHeight
    $fosc = "$($Finestra.Tag)" -eq 'Fosc'
    $fons = if ($fosc) { [System.Windows.Media.Brushes]::Black } else { [System.Windows.Media.Brushes]::White }
    $dc = $dibuix.RenderOpen()
    $dc.DrawRectangle($fons, $null, $rect)
    $dc.DrawRectangle((New-Object System.Windows.Media.VisualBrush $contingut), $null, $rect)
    $dc.Close()
    $escala = 1.5
    $bmp = New-Object System.Windows.Media.Imaging.RenderTargetBitmap ([int]($rect.Width * $escala)), ([int]($rect.Height * $escala)), (96 * $escala), (96 * $escala), ([System.Windows.Media.PixelFormats]::Pbgra32)
    $bmp.Render($dibuix)
    $png = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $png.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bmp))
    $flux = [IO.File]::Create($Cami)
    try { $png.Save($flux) } finally { $flux.Dispose() }
}
