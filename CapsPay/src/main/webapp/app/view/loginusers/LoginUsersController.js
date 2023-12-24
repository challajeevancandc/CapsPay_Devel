/**
 * Login Users view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.loginusers.LoginUsersController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.loginusers-viewctrl',
	requires : ['CapsPay.view.main.Main'],

	parentViewController : null,
	tempList : [],

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			if (selectedRecord.data.loginSuccess) {
				Helper.addUserInfo(selectedRecord.data);
				// Helper.setLoginUserId(result.securityUserId);
				Helper.setLoginData(selectedRecord.data);	
				var currentDate = new Date();
				Helper.CURRENT_YEAR = currentDate.getFullYear();
				// store secured token for timecard communications
				//localStorage.setItem('securedToken', selectedRecord.data.securedToken);
				// store user and header information in local storage    						
				localStorage.setItem('userId', selectedRecord.data.userId);
				localStorage.setItem('securityUserId', selectedRecord.data.securityUserId);
				Helper.setLoginUserId(selectedRecord.data.securityUserId);
				Helper.setLastLoginDateTime(selectedRecord.data.securityUserId);
				if (selectedRecord.data.eorId != 0 || selectedRecord.data.clientId != 0) {
					localStorage.setItem('eorId', selectedRecord.data.eorId);
					localStorage.setItem('clientId', selectedRecord.data.clientId);
					localStorage.setItem('clientName', selectedRecord.data.clientName);
					localStorage.setItem('projectId', selectedRecord.data.projectId);
					localStorage.setItem('batchId', 0);
					localStorage.setItem('batchType', '');
				} else {
					if (localStorage.getItem('eorId')) {
						localStorage.setItem('eorId', localStorage.getItem('eorId'));
					} else {
						localStorage.setItem('eorId', 0);
					}
					if (localStorage.getItem('clientId')) {
						localStorage.setItem('clientId', localStorage.getItem('clientId'));
					} else {
						localStorage.setItem('clientId', 0);
					}
					if (localStorage.getItem('clientName')) {
						localStorage.setItem('clientName', localStorage.getItem('clientName'));
					} else {
						localStorage.setItem('clientName', '');
					}
					if (localStorage.getItem('projectId')) {
						localStorage.setItem('projectId', localStorage.getItem('projectId'));
					} else {
						localStorage.setItem('projectId', 0);
					}
					if (localStorage.getItem('batchId')) {
						localStorage.setItem('batchId', localStorage.getItem('batchId'));
					} else {
						localStorage.setItem('batchId', 0);
					}
					if (localStorage.getItem('batchType')) {
						localStorage.setItem('batchType', localStorage.getItem('batchType'));
					} else {
						localStorage.setItem('batchType', '');
					}
				}
				// for permission
				if (selectedRecord.data.userSecurables) {
					Permission.setUserSecurablesList(selectedRecord.data.userSecurables);
				}
				if (selectedRecord.data.userRoles) {
					Permission.setUserRolesList(selectedRecord.data.userRoles);
					// Permission.setIsMasterAdmin(Permission.isUserAdmin(result.userRoles));
				}
				if (selectedRecord.data.admin) {
					Permission.setIsMasterAdmin(selectedRecord.data.admin);
				} else {
					Permission.setIsMasterAdmin(false);
				}
				
				me.getView().destroy();
				// Add the main view to the viewport
				Ext.widget('app-main');
				// Display login user
				var systemMsg = '<p id="prodMaintenanceMsg" class="capspay marquee"><span>' + selectedRecord.data.systemMessage + '</span></p>';
				Ext.ComponentQuery.query('#loggedInUserDisplayLbl')[0].setText(Ext.util.Format.ellipsis(selectedRecord.data.userId, 25, false));
	
				Ext.Ajax.setDefaultHeaders({
					'securedToken' : selectedRecord.data.securedToken
				});
				Ext.util.Cookies.set("CNC", Helper.encryptData(new Date().getTime()));
				if (selectedRecord.data.systemMessage != undefined && selectedRecord.data.systemMessage != "") {
					Ext.get('prodMaintenanceMessage').update(systemMsg);
					Ext.Msg.show({
						title : 'Info',
						msg : selectedRecord.data.systemMessage,
						icon : Ext.Msg.INFO,
						buttons : Ext.Msg.OK
					});
				}
				var counter = 0;
				me.checkSessionTimeout(counter);
			} else if (selectedRecord.data.systemDown == true) {
				me.getView().destroy();
				Ext.Msg.show({
					title : 'Error',
					msg : selectedRecord.data.systemMessage,
					icon : Ext.Msg.ERROR,
					buttons : Ext.Msg.OK
				});
			}
		}
	},
	
	checkSessionTimeout : function(counter) {
		//Ext.Msg.alert('Inside login users Timedout','inside timeout - '+counter);
		var me = this;
		var status = false;
		var timeout = setTimeout(function() {
			me.checkSessionTimeout(counter=+1);
		}, (60*60*1000));
		
		Ext.Ajax.request({
			url : 'loginController/checkSession',
			method : 'GET',
			success : function(response) {
				var result = Ext.decode(response.responseText);
				console.log('checksession success');
				if(result.securedToken != null){
					status =  true;
				}
				window.myvar = result.securedToken;
				
				if(!status && counter>0){		
					if (window.isExternal != 1){
					var mainView = Ext.ComponentQuery.query('app-main')[0];
					if (mainView) {
						mainView.destroy();
					}
					
					sessionStorage.removeItem("CapsPayLoggedIn");
						//Helper.capsPayLogout();
						Helper.setIsAdminApp(true);
						Ext.Ajax.setDefaultHeaders ({
							'securedToken' : ''
						});
						var oktaLoginUrl = window.oktaLoginUrl;
                        var internalOktaSessionCloseUrl = window.internalOktaSessionCloseUrl;
                        var externalOktaSessionCloseUrl = window.externalOktaSessionCloseUrl;
                        var oktaLogoutUrl = window.oktaLogoutUrl;
						Ext.Ajax.on("beforerequest",function(con) {
						  	con.setUseDefaultXhrHeader(false);
						  	con.setWithCredentials(true);
						}); 
						Ext.Ajax.request({
						    url : internalOktaSessionCloseUrl,
							timeout : 360000,
							method : 'DELETE',
							cors : true,
							async : false,
							headers : {
								'Access-Control-Allow-Origin': "*"
							},
							success : function(response) {							
								console.log("internal okta logout");
							},
							failure : function(response) {
								console.error("Failed internalOktaSessionCloseUrl");
							}
						});
						
						
						Ext.Ajax.request({
						    url : externalOktaSessionCloseUrl,
							timeout : 360000,
							method : 'DELETE',
							async : false,
							headers : {
								'Access-Control-Allow-Origin': "*"
							},
							cors : true,
							success : function(response) {
								console.log('external logout success');
							},
							failure : function(response) {
								console.error("error occurred external session close");
							}
						});
						Ext.Ajax.request({
							url : 'loginController/logout',
							timeout : 360000,
							method : 'GET',
							async : false,
							success : function(response) {	
								console.log("capspay  logout");
								Helper.otherServicesLogout();
								
								var authClient= window.authClient;
								authClient.signOut()
								.then(function() {
									console.log('successfully logged out');
								})
								.fail(function(err) {
									console.error(err);
								});
								//window.localStorage.clear();
								//location.href = oktaLoginUrl+"?fromURI="+window.currentHost;
			            		//return;
							},
							failure : function(response) {
								Helper.otherServicesLogout();
								console.log("capspay  logout fail");
							}
						});
					}
					else{	
					var mainView = Ext.ComponentQuery.query('app-main')[0];
					if (mainView) {
						mainView.destroy();
					}
					Ext.WindowManager.each(function(cmp) {
						cmp.destroy(); 
					});
					// clear the session storage
					sessionStorage.removeItem("CapsPayLoggedIn");
					Ext.Ajax.request({
					    url : 'loginController/logout',
						timeout : 360000,
						method : 'GET',
						success : function(response) {							
							console.log("Timedout  logout");
							window.myvar='';
							Helper.otherServicesLogout();
							console.clear();
							window.localStorage.clear();
							Ext.Msg.show({
				    			title : 'Session Timedout',
				    			msg : 'Your session is expired/timedout. Please login again',
				    			buttons : Ext.Msg.OK,
				    			icon : Ext.Msg.Error,
				    			fn : function(btn) {
				    				//Ext.widget('login');
				    				//Ext.Msg.alert('Session Timedout','');
				    				location.href = window.oktaLoginUrl+"?fromURI="+window.currentHost;
				    			}
							});
							
							Ext.Ajax.setDefaultHeaders({'securedToken': ''});
							clearTimeout(timeout);
							
						},
						failure : function(response) {
							window.localStorage.clear();
		            		return;
						}
					});
					
					}//Ext.Msg.alert('Session Timedout','');
				}
			},
			failure : function(response){
				console.log('fail check session from gtn');
				status = false;
			}
		});	
	}

});