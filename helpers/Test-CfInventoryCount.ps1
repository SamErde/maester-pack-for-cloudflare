function Test-CfInventoryCount {
    [CmdletBinding()]
    param($Value)

    # JSON deserializers return integral, floating-point, decimal or large integer numbers.
    if ($Value -isnot [int] -and $Value -isnot [long] -and $Value -isnot [bigint] -and
        $Value -isnot [double] -and $Value -isnot [decimal] -and $Value -isnot [float]) {
        return $false
    }
    return $Value -ge 0 -and ($Value % 1) -eq 0
}
