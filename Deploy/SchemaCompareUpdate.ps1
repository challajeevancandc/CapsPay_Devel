
Param(
    
        
        [Parameter(Mandatory=$true)]
        $logfolder,
    
        #Primary server, SQL instance
        [Parameter(Mandatory=$true)]
        $scriptsFolderPath,

        [Parameter(Mandatory=$true)] 
        $TargetServer,

               
        [Parameter(Mandatory=$true)]
        $TargetDB,
	
	[Parameter(Mandatory=$true)]
        $filter,
	
	[Parameter(Mandatory=$true)]
        $options,

        # This would clean builds older than last 2 builds
        [int]$BuildCleanupCount = 2,

        #Compare Options
        # Acceptable Values : https://documentation.red-gate.com/display/SC11/Options+used+in+the+command+line
        #ii - Ignore Indexes
        #if - Ignore fill factor on constraints
        
        #$options = 'if,IgnoreComments,IgnoreIndexes' 
	$til = "READ COMMITTED"                  
       
    

   )
# ==============================================================================
# Path to SQLCompare.exe
$SQLComparePath = "C:\Program Files (x86)\Red Gate\SQL Compare 14\SQLCompare.exe"

 #Create the log folder if not exists
if(!(Test-Path filesystem::$logfolder)){New-Item -ItemType Directory -path filesystem::$logfolder}
#Delete all file contents before creating the next comparision
Get-ChildItem -Path $logfolder -Include *.* -File -Recurse | foreach { $_.Delete()}
 
# sets up the deployment resources and exports them to disk
#$filter = 'C:\CapsPay_TEST\$($filterName)'

$Options = "IgnoreCheckConstraints,IgnoreComments,IgnoreConstraintAndIndexNames,IgnoreConstraintNames,IgnoreFillFactor,IgnoreForeignKeys,IgnorePermissions,IgnoreSchemaObjectAuthorization,IgnoreSystemNamedConstraintAndIndexNames,IgnoreSystemNamedConstraintNames,IgnoreUserProperties,IgnoreUsersPermissionsAndRoleMemberships,IgnoreWhiteSpace"
  
# Compare the scripts folder to the database and synchronize the database to match
# NB. Have set SQL Compare to abort on medium level warnings.  
$arguments = @("/scripts1:$($scriptsFolderPath)", "/s2:$($TargetServer)", "/database2:$($TargetDB)", "/filter:$($filter)",  "/Include:Identical", "/options:$($options)", "/scriptfile:$($logfolder)\Update.sql", "/r:$($logfolder)\Changes.html", "/reportType:Simple",  "/til:$($til)", "/force")

 write-host $arguments
  & $SQLComparePath $arguments
  "Exit Code: $LASTEXITCODE"

# Delete the folders older than 5 builds

#[int]$CurrentBuildNum = $logfolder.split("\")[-1]
#$MainFolder = (get-item $logfolder ).parent.FullName
#$folders = Get-ChildItem -Path $MainFolder
#
#foreach($folder in $folders.name){
#
#if ([int]$folder -le ($CurrentBuildNum-$BuildCleanupCount)){
#
#remove-item -path $MainFolder\$folder  -Force -Recurse -ErrorAction SilentlyContinue
#
##Write-Output $MainFolder\$folder 
#}
#
#}