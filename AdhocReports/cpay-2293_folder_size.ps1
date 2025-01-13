# Full Path of the parent folder
$FolderPath = "define path"
 
# Get All Folders from the parent folder
$Folders = Get-ChildItem -Directory -Path $FolderPath
 
# Loop through Each folder
$Folders | ForEach-Object {    
        $FolderSize  =  Get-Childitem -Path $_.FullName -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
        $FolderSizeInGB = "{0:N10} " -f ($folderSize.Sum / 1GB)
        # Collect File Stats using custom object
        [pscustomobject]@{
            FolderName = $_.Name
            SizeGB   =  $FolderSizeInGB
            FileCount = (Get-ChildItem -Path $_.FullName -Recurse -File).Count
            FullPath = $_.FullName           
            
        }
}