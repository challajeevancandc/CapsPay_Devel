<%@ page language="java" contentType="text/html; charset=ISO-8859-1"
    pageEncoding="ISO-8859-1"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<html>
<head>
<script type="text/javascript">
//to change the theme dynamically
 	function changeCSS(cssFile) {
     var newlink = document.createElement("link");
     newlink.setAttribute("rel", "stylesheet");
     newlink.setAttribute("id", "themeCss");
     newlink.setAttribute("type", "text/css");
     newlink.setAttribute("href", cssFile);
     document.getElementsByTagName("head").item(0).appendChild(newlink);
    
   }
   //Checking web storage support like localstorage or session storage
 	if(typeof(Storage) !== "undefined") {
	    // Code to get the new theme
	    var themeCSS=sessionStorage.getItem('newTheme');
	    if(themeCSS==undefined){
	    	//default theme
	    	/* themeCSS="javascript/extjs-5.1/ext-theme-neptune/ext-theme-neptune-all.css";
	    	sessionStorage.setItem('newTheme',"javascript/extjs-5.1/ext-theme-neptune/ext-theme-neptune-all.css"); */
	    	/*added extjs 6 theme triton*/
	    	themeCSS="javascript/extjs-6.0/theme-neptune/resources/theme-neptune-all.css";
	    	sessionStorage.setItem('newTheme',"javascript/extjs-6.0/theme-neptune/resources/theme-neptune-all.css");
	    	changeCSS(themeCSS);
	    }
	    else{
	    	changeCSS(themeCSS);
	    }
	} else {
	    alert('Sorry ! No Web Storage Support');
	} 
    </script>
<meta http-equiv="Content-Type" content="text/html; charset=ISO-8859-1">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
<title>CapsPay</title>
	<!-- Extjs library inclusion -->
    <script type="text/javascript" src="javascript/extjs-6.0/ext-all-debug.js"></script>
    <!-- Extjs ux library inclusion -->
    <script type="text/javascript" src="javascript/extjs-6.0/packages/ux/classic/ux-debug.js"></script>
    <!--  ux css file -->
    <link rel="stylesheet" type="text/css" 	href="javascript/extjs-6.0/packages/ux/classic/classic/resources/ux-all.css">
    <!--  User define css file -->
    <link rel="stylesheet" type="text/css" 	href="resources/css/CapsPay.css">
    <!--  User define js files -->
    <script type="text/javascript" src="javascript/app.js"></script>
</head>
<body>

</body>
</html>