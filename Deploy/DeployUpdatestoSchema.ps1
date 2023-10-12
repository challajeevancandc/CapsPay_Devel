
Param(
    
    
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
$SQLComparePath = "C:\Program Files (x86)\Red Gate\SQL Compare 15\SQLCompare.exe"

# sets up the deployment resources and exports them to disk
#$filter = 'C:\CapsPay_TEST\$($filterName)'
  
# Compare the scripts folder to the database and synchronize the database to match
# NB. Have set SQL Compare to abort on medium level warnings.  
$arguments = @("/scripts1:$($scriptsFolderPath)", "/s2:$($TargetServer)", "/database2:$($TargetDB)", "/filter:$($filter)", "/Include:Identical", "/options:$($options)", "/til:$($til)", "/force", "/sync")

 write-host $arguments
  & $SQLComparePath $arguments
  "Exit Code: $LASTEXITCODE"
