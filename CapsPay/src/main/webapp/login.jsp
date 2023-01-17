<%@ page language="java" contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1"%>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<!DOCTYPE HTML>
<html>
<%@ page language="java" import="java.util.*" %> 
<%@ page import = "java.util.ResourceBundle" %>
<%
	ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
	String serverEnvironment = resource.getString("serverEnvironment");
	String buildNumber = resource.getString("buildNumber");
	String oktaLoginUrl= resource.getString("oktaLoginUrl");
	String internalOktaSessionCloseUrl= resource.getString("internalOktaSessionCloseUrl");
	String externalOktaSessionCloseUrl= resource.getString("externalOktaSessionCloseUrl");
	String oktaLogoutUrl= resource.getString("oktaLogoutUrl");
	String issuerUrl= resource.getString("issuerUrl");
	String issuer= resource.getString("issuer");
	String clientId= resource.getString("clientId");

	if (serverEnvironment.startsWith("$")) {
		serverEnvironment = "LOCAL";
	}

	if (buildNumber.startsWith("$")) {
		buildNumber = "0";
	}
	String securedToken = (String)request.getSession().getAttribute("securedToken"); 
	ArrayList securedTokenNames = (ArrayList)request.getSession().getAttributeNames();
	
	
%>

<c:set var="serverEnvironment" scope="session" value="<%=serverEnvironment %>" />
<c:set var="buildNumber" scope="session" value="<%=buildNumber %>"/>

<head>
    <meta http-equiv="X-UA-Compatible" content="IE=edge">    
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">    
	<meta charset="UTF-8">
    <title>CapsPay</title>

	<style type="text/css">
		body {
			margin: 2;
		}
		/*****This is the initial loading css file do not write any css class in this file*****/
		.cs-loader {
		  position: absolute;
		  top: 0;
		  left: 0;
		  height: 100%;
		  width: 100%;
		}
		
		.cs-loader-inner {
		  transform: translateY(-50%);
		  top: 50%;
		  position: absolute;
	    	width: 100%;
		  color: #FFF;
		  padding: 0;
		  text-align: center;
		}
		
		.cs-loader-inner label {
		  font-size: 20px;
		  opacity: 0;
		  display:inline-block;
		}
		
		@keyframes lol {
		  0% {
		    opacity: 0;
		    transform: translateX(-300px);
		  }
		  33% {
		    opacity: 1;
		    transform: translateX(0px);
		  }
		  66% {
		    opacity: 1;
		    transform: translateX(0px);
		  }
		  100% {
		    opacity: 0;
		    transform: translateX(300px);
		  }
		}
		
		@-webkit-keyframes lol {
		  0% {
		    opacity: 0;
		    -webkit-transform: translateX(-300px);
		  }
		  33% {
		    opacity: 1;
		    -webkit-transform: translateX(0px);
		  }
		  66% {
		    opacity: 1;
		    -webkit-transform: translateX(0px);
		  }
		  100% {
		    opacity: 0;
		    -webkit-transform: translateX(300px);
		  }
		}
		
		.cs-loader-inner label:nth-child(6) {
		  -webkit-animation: lol 3s infinite ease-in-out;
		  animation: lol 3s infinite ease-in-out;
		}
		
		.cs-loader-inner label:nth-child(5) {
		  -webkit-animation: lol 3s 100ms infinite ease-in-out;
		  animation: lol 3s 100ms infinite ease-in-out;
		}
		
		.cs-loader-inner label:nth-child(4) {
		  -webkit-animation: lol 3s 200ms infinite ease-in-out;
		  animation: lol 3s 200ms infinite ease-in-out;
		}
		
		.cs-loader-inner label:nth-child(3) {
		  -webkit-animation: lol 3s 300ms infinite ease-in-out;
		  animation: lol 3s 300ms infinite ease-in-out;
		}
		
		.cs-loader-inner label:nth-child(2) {
		  -webkit-animation: lol 3s 400ms infinite ease-in-out;
		  animation: lol 3s 400ms infinite ease-in-out;
		}
		
		.cs-loader-inner label:nth-child(1) {
		  -webkit-animation: lol 3s 500ms infinite ease-in-out;
		  animation: lol 3s 500ms infinite ease-in-out;
		}
		.environmentBanner
		{
			color: #757575;
			font-weight: 500;
			font-size: 13px;
			font-family: sans-serif;	
			margin: 20px;		
		}
				
		.browserWarningMsg {			
			font-weight: bold;
			float: left;
			color: #F44336 !important;	
		}
		
		.serverEnvBanner {
			float: right;
			display: block;			
		}
		.serverEnvBanner b {
			padding: 5px;						
		}		
	</style>
	<c:choose>
		<c:when test="${serverEnvironment eq 'PROD' || serverEnvironment eq 'STAGE'}">
			<link rel="stylesheet" type="text/css" href="build/production/CapsPay/classic/resources/CapsPay-all.css?buildNumber=<%= buildNumber %>">	
		</c:when>
		<c:when test="${serverEnvironment eq 'TEST' || serverEnvironment eq 'DEV' || serverEnvironment eq 'UAT'}">
			<link rel="stylesheet" type="text/css" href="build/testing/CapsPay/classic/resources/CapsPay-all.css?buildNumber=<%= buildNumber %>">	
		</c:when>
	</c:choose>
	
    <link rel="stylesheet" type="text/css" 	href="resources/css/CapsPay.css?buildNumber=<%= buildNumber %>"> 
    <script type="text/javascript" src="newrelic-login.js"></script>
    <script type="text/javascript" src="jquery-3.6.3.min.js"></script>
	<script type="text/javascript" src="jquery.mask.min.js"></script>
</head>

<body style="background-color:rgb(173, 212, 243)">
	<%-- <div class="environmentBanner">
		<div class="browserWarningMsg">
			Chrome and Safari are the only supported browsers for CAPS Pay External Portal. The recommended browser for the Portal is Chrome.
		</div>
		<div class="serverEnvBanner">
			<span>Environment: <b><%=serverEnvironment %></b></span>
			<span>Build Number: <b><%=buildNumber%></b></span>			
		</div>									
	</div> --%>
 	<div id="intialLoadinMask" class="cs-loader">
        <div class="cs-loader-inner">
            <label><ul><li> </li> </ul></label>
            <label><ul><li> </li> </ul></label>
            <label><ul><li> </li> </ul></label>
            <label><ul><li> </li> </ul></label>
            <label><ul><li> </li> </ul></label>
            <label><ul><li> </li> </ul></label>
        </div>
    </div>
    
    <script>
     var searchParams = window.location.search;
     var issuerUrl = "<%=issuerUrl%>";
	 window.alert("searchParams  -"+searchParams+" \nsearchParams len - "+searchParams.length);
	 window.alert(searchParams.includes("?iss=") +" | "+searchParams.split("=")[1].replace(/%2F/g, "/").replace(/%3A/g, ":"));
	 window.alert(issuerUrl);
	 window.alert(searchParams.split("=")[1].replace(/%2F/g, "/").replace(/%3A/g, ":")==issuerUrl);
	 if(searchParams.length>0){
		 if(!(searchParams.includes("?iss=") && 
				 searchParams.split("=")[1].replace(/%2F/g, "/").replace(/%3A/g, ":")==issuerUrl)){
			 window.location.replace("400.html"); 
		 }
	 } 
    </script>
    
    <script src="okta-auth-js.min.js" type="text/javascript"></script>
	<script>
	console.log("Hello " + (window === window.parent) ? false : true);
	
	 if(window === window.parent) {
	    	console.log("Same site");
	    } else {
	    	console.log("Different site");
	    	window.stop();
	    	window.location.href="about:blank";
	    }
	 var currentTokenNames = "<%=securedTokenNames%>";
	 window.alert("currentTokenNames"+"-"+currentTokenNames);
	 var currentToken = "<%=securedToken%>";
	 window.alert("currentToken"+"-"+currentToken);	 	
			// used by okta auth.js
			var currentHost = window.location.href;
	      	window.currentHost=currentHost;
	      	window.alert("currentHost"+"-"+currentHost);
		    var oktaLoginUrl ="<%=oktaLoginUrl%>";
		    window.alert("oktaLoginUrl"+"-"+oktaLoginUrl);
	        window.oktaLoginUrl = oktaLoginUrl;
		    window.alert("window.oktaLoginUrl"+"-"+window.oktaLoginUrl);
		    window.internalOktaSessionCloseUrl = "<%=internalOktaSessionCloseUrl%>";
		    window.alert("window.internalOktaSessionCloseUrl"+"-"+window.internalOktaSessionCloseUrl);
		    window.externalOktaSessionCloseUrl = "<%=externalOktaSessionCloseUrl%>";
		    window.alert("window.externalOktaSessionCloseUrl"+"-"+window.externalOktaSessionCloseUrl);
		    window.oktaLogoutUrl = "<%=oktaLogoutUrl%>";
		    window.alert("window.oktaLogoutUrl"+"-"+window.oktaLogoutUrl);
			var n = currentHost.indexOf('?');
			if (n > 0) {
				currentHost = currentHost.substring(0, n != -1 ? n : currentHost.length);
			} else {
				n = currentHost.indexOf('#');
				if (n > 0) {
					currentHost = currentHost.substring(0, n != -1 ? n : currentHost.length);
				}
			}
			window.currentHost=currentHost;
			var oktaAuthConfig = {		
				url: "<%=issuerUrl%>", //issuerUrl
				// Optional config
				issuer: "<%=issuer%>",
				clientId: "<%=clientId%>",
				redirectUri: currentHost, //redirectUri	
				// TokenManager config
				tokenManager: {
					storage: 'sessionStorage'
				}
			}
			var authClient = new OktaAuth(oktaAuthConfig);
			window.alert("authClient"+"-"+authClient.token);
			window.authClient = authClient;
			window.alert("currentToken"+"-"+currentToken);
		 if(currentToken === null || currentToken.length === 0 || currentToken == "null"){
		    authClient.token.getWithoutPrompt({
		    	responseType: ['token'],
		    	scopes: [ 'openid', 'profile', 'email', 'phone' ]
		    }).then(function(tokenOrTokens) {
		    	console.log(tokenOrTokens);
		    	var accessToken = tokenOrTokens[0].accessToken;
		    	window.alert("accessToken"+"-"+accessToken);
		    	//To access globally in Application 
		    	window.myvar = accessToken;
		    	//To decode access token
		    	var playload = JSON.parse(atob(tokenOrTokens[0].accessToken.split('.')[1]));
		    	window.alert("authClient playload "+"-"+playload);
		    	console.log(playload);
		    }).catch(function(err) {
		    	console.log('err', err);
		    });
			authClient.session.exists()
			.then(function(exists) {
				exists=true;
				window.alert("exists : " + exists);
				
				if (exists) {
					window.alert("accessToken : "+accessToken);
					if (accessToken === "undefined") {
						window.alert("accessToken : "+accessToken+" | "+oktaLoginUrl+"?fromURI="+currentHost);
						location.href =	oktaLoginUrl+"?fromURI="+currentHost;
					} else {
						console.log('session exists: ', exists);
					}
			  	} else {
			  		console.log('no okta session');
			  		window.alert(oktaLoginUrl+"?fromURI="+currentHost);
			  		location.href =	oktaLoginUrl+"?fromURI="+currentHost;
			  	}
			});
		} else {
			window.myvar=currentToken;
		}
      	
    </script>
      
	<script type="text/javascript">
		window.isExternal = 0;
        var Ext = Ext || {}; // Ext namespace won't be defined yet...

        var $j = jQuery.noConflict();
        
        // This function is called by the Microloader after it has performed basic
        // device detection. The results are provided in the "tags" object. You can
        // use these tags here or even add custom tags. These can be used by platform
        // filters in your manifest or by platformConfig expressions in your app.
        //
        Ext.beforeLoad = function (tags) {
            var s = location.search,  // the query string (ex "?foo=1&bar")
                profile;

            // For testing look for "?classic" or "?modern" in the URL to override
            // device detection default.
            //
            if (s.match(/\bclassic\b/)) {
                profile = 'classic';
            }
            else if (s.match(/\bmodern\b/)) {
                profile = 'modern';
            }
            else {
                profile = tags.desktop ? 'classic' : 'modern';
                //profile = tags.phone ? 'modern' : 'classic';
            }

            Ext.manifest = profile; // this name must match a build profile name

            // This function is called once the manifest is available but before
            // any data is pulled from it.
            //
            //return function (manifest) {
                // peek at / modify the manifest object
            //};
        };       
       	var serverEnv = "${serverEnvironment}";
    </script>
	<c:choose>
		<c:when test="${serverEnvironment eq 'PROD' || serverEnvironment eq 'STAGE'}">
			<script type="text/javascript" src="ext/build/ext-all.js?buildNumber=<%= buildNumber %>"></script>
			<script type="text/javascript" src= "build/production/CapsPay/classic/app.js?buildNumber=<%= buildNumber %>"></script>
			
			<script type="text/javascript" src= "build/production/CapsPay/lib/comma-separated-values/csv.min.js?buildNumber=<%= buildNumber %>"></script>
			<script type="text/javascript" src= "build/production/CapsPay/lib/filesaver/FileSaver.min.js?buildNumber=<%= buildNumber %>"></script>
			<script type="text/javascript" src= "build/production/CapsPay/lib/fuzzyset.js/lib/fuzzyset.js?buildNumber=<%= buildNumber %>"></script>
			<script type="text/javascript" src= "build/production/CapsPay/lib/js-xls/dist/xls.min.js?buildNumber=<%= buildNumber %>"></script>
			<script type="text/javascript" src= "build/production/CapsPay/lib/js-xlsx/dist/xlsx.full.min.js?buildNumber=<%= buildNumber %>"></script>
		</c:when>
		<c:when test="${serverEnvironment eq 'TEST' || serverEnvironment eq 'DEV' || serverEnvironment eq 'UAT'}">
			<script type="text/javascript" src="ext/build/ext-all-debug.js?buildNumber=<%= buildNumber %>"></script>
			<script type="text/javascript" src= "build/testing/CapsPay/classic/app.js?buildNumber=<%= buildNumber %>"></script>
			
			<script type="text/javascript" src= "build/testing/CapsPay/lib/comma-separated-values/csv.min.js?buildNumber=<%= buildNumber %>"></script>
			<script type="text/javascript" src= "build/testing/CapsPay/lib/filesaver/FileSaver.min.js?buildNumber=<%= buildNumber %>"></script>
			<script type="text/javascript" src= "build/testing/CapsPay/lib/fuzzyset.js/lib/fuzzyset.js?buildNumber=<%= buildNumber %>"></script>
			<script type="text/javascript" src= "build/testing/CapsPay/lib/js-xls/dist/xls.min.js?buildNumber=<%= buildNumber %>"></script>
			<script type="text/javascript" src= "build/testing/CapsPay/lib/js-xlsx/dist/xlsx.full.min.js?buildNumber=<%= buildNumber %>"></script>
		</c:when>
		<c:otherwise>
			<script id="microloader" data-app="69555b59-c06e-4c3c-a9f7-971f5931242f" type="text/javascript" src="bootstrap.js"></script>	 	
		</c:otherwise>
	</c:choose>
	
	
</body>
</html>