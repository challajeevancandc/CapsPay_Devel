/**
 * Login Controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.login.LoginController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.login',
	onEnterClick : function(button, e, options) {
		if (e.getKey() == e.ENTER) {
			this.onLoginButtonClick(button, e, options);
		}
	},
	onLoginButtonClick : function(button, e, options) {
		var formPanel = this.lookupReference('loginform');
		var user = formPanel.down('textfield[name=userId]').getValue();
		var pass = formPanel.down('textfield[name=pwrd]').getValue();
		var encrypted = this.encryptData(pass);
		Helper.showProgressWin('Loading...', 'Please wait...');
		if (formPanel.isValid()) {
			var me = this;
			Ext.Ajax.request({
				url : 'loginController/login',
				jsonData : {'userId':user,'password':encrypted},
				method : 'POST',
				success : function(conn, response, options, eOpts) {
					Ext.MessageBox.hide();
					var result = Ext.JSON.decode(conn.responseText, true); // #1
					if (!result) {
						result = {};
						result.loginSuccess = false;
						result.errorMessage = conn.responseText;
					}

					if (result.loginSuccess) {
						// Helper.setLoginUserId(result.securityUserId);
						Helper.setLoginData(result);
						var currentDate = new Date();
						Helper.CURRENT_YEAR = currentDate.getFullYear();
						// store secured token for timecard communications
						//localStorage.setItem('securedToken', result.securedToken);
						// store user and header information in local storage
						me.setLocalStorageValue(result);
						// set LastLogin Date time
						Helper.setLastLoginDateTime(result.securityUserId);
						// for permission
						if (result.userSecurables) {
							Permission.setUserSecurablesList(result.userSecurables);
						}
						if (result.userRoles) {
							Permission.setUserRolesList(result.userRoles);
							// Permission.setIsMasterAdmin(Permission.isUserAdmin(result.userRoles));
						}
						if (result.admin) {
							Permission.setIsMasterAdmin(result.admin);
						} else {
							Permission.setIsMasterAdmin(false);
						}
						// end
						// Remove Login Window
						if (me.getView() != undefined) {
							me.getView().destroy();
						}
						// Add the main view to the viewport
						Ext.widget('app-main');
						// Display login user
						var systemMsg = '<p id="prodMaintenanceMsg" class="capspay marquee"><span>' + result.systemMessage + '</span></p>';
						Ext.ComponentQuery.query('#loggedInUserDisplayLbl')[0].setText(Ext.util.Format.ellipsis(user, 25, false));
						window.myvar = result.securedToken;
						Ext.Ajax.setDefaultHeaders({
							'securedToken' : result.securedToken
						});
						Ext.util.Cookies.set("CNC", Helper.encryptData(new Date().getTime()));
						if (result.systemMessage != undefined && result.systemMessage != "") {
							Ext.get('prodMaintenanceMessage').update(systemMsg);
							Ext.Msg.show({
								title : 'Info',
								msg : result.systemMessage,
								icon : Ext.Msg.INFO,
								buttons : Ext.Msg.OK
							});
						}

					} else if (result.passwordChange == true) {
						me.getView().destroy();

						// Add the Change Password
						Ext.widget('change-password');
						Ext.ComponentQuery.query('#displayUserId')[0].setValue(Ext.util.Format.ellipsis(user, 25, false));
						Ext.ComponentQuery.query('#displayPassword')[0].setValue(Ext.util.Format.ellipsis(pass, 25, false));
						if (result.lastPasswordUpdatedDate == null) {
							Ext.ComponentQuery.query('#isChangePasswordItemId')[0].setDisabled(Ext.util.Format.ellipsis(true, 25, false));
						}
						if (result.securityQuestionId1 == null || result.securityQuestionId1 == 0) {
							Ext.ComponentQuery.query('#isChangeSecurityQuestionsItemId')[0].setDisabled(Ext.util.Format.ellipsis(true, 25, false));
						} else {
							Ext.ComponentQuery.query('#isChangeSecurityQuestionsItemId')[0].setValue(Ext.util.Format.ellipsis(false, 25, false));
						}
					} else if (result.loginSuccess == false) {
						Ext.Msg.show({
							title : 'Error',
							msg : result.errorMessage,
							icon : Ext.Msg.ERROR,
							buttons : Ext.Msg.OK
						});
					} else if (result.systemDown == true) {
						Ext.Msg.show({
							title : 'Error',
							msg : result.systemMessage,
							icon : Ext.Msg.ERROR,
							buttons : Ext.Msg.OK
						});
					}
					var counter = -1;
					me.checkSession(counter);
				},
				failure : function(conn, response, options, eOpts) {
					Ext.MessageBox.hide();
					Ext.Msg.show({
						title : 'Error',
						msg : 'Invalid username or password',
						icon : Ext.Msg.ERROR,
						buttons : Ext.Msg.OK
					});
				}
			});

		}
	},
	
	checkSession : function(counter) {
		var me = this;

		var status = false;
		var timeout = setTimeout(function() {
			me.checkSession(counter=+1);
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
								location.href = oktaLoginUrl+"?fromURI="+window.currentHost;
			            		return;
							},
							failure : function(response) {
								Helper.otherServicesLogout();
								console.log("capspay  logout fail");
							}
						});
					}		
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
				    			msg : 'Your session is expired/timeout. Please login again',
				    			buttons : Ext.Msg.OK,
				    			icon : Ext.Msg.Error,
				    			fn : function(btn) {
				    				Ext.widget('login');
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
					//Ext.Msg.alert('Session Timedout','');
				}
			},
			failure : function(response){
				console.log('fail check session from gtn');
				status = false;
			}
		});
		
		/*
		Ext.Ajax.request({
			url : 'loginController/checkSession',
			method : 'GET',
			success : function(response) {
				var result = Ext.decode(response.responseText);
				console.log('success');
				if(result.securedToken != null){
					status =  true;
				}
				window.myvar = result.securedToken;
				
				if(!status && counter>0){			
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
							Ext.Msg.show({
				    			title : 'Session Timedout',
				    			msg : 'Your session is expired/timeout. Please login again',
				    			buttons : Ext.Msg.OK,
				    			icon : Ext.Msg.Error,
				    			fn : function(btn) {
				    				//Ext.widget('login');
				    				Ext.Msg.alert('Session Timedout','');
				    				window.localStorage.clear();
									Ext.Ajax.setDefaultHeaders({'securedToken': ''});
									clearTimeout(timeout);
				    				location.href = window.oktaLoginUrl+"?fromURI="+window.currentHost;
				    			}
							});
							
							
						},
						failure : function(response) {
							window.localStorage.clear();
		            		return;
						}
					});

					
					//Ext.Msg.alert('Session Timedout','');
				}
			},
			failure : function(response){
				console.log('fail check session from gtn');
				status = false;
			}
		});
		*/
	},
	
	encryptData : function(str) {
	    if (!str) str = "";
	    str = (str == "undefined" || str == "null") ? "" : str;
	    try {
	        var key = 146;
	        var pos = 0;
	        ostr = '';
	        while (pos < str.length) {
	            ostr = ostr + String.fromCharCode(str.charCodeAt(pos) ^ key);
	            pos += 1;
	        }

	        return ostr;
	    } catch (ex) {
	        return '';
	    }
},

	// setting local storage value
	setLocalStorageValue : function(result) {
		localStorage.setItem('userId', result.userId);
		localStorage.setItem('securityUserId', result.securityUserId);
		Helper.setLoginUserId(result.securityUserId);
		if (result.eorId != 0 || result.clientId != 0) {
			localStorage.setItem('eorId', result.eorId);
			localStorage.setItem('clientId', result.clientId);
			localStorage.setItem('clientName', result.clientName);
			localStorage.setItem('projectId', result.projectId);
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
	},
	onChangePasswordButtonClick : function() {
		var formPanel = this.lookupReference('loginform');
		var user = formPanel.down('textfield[name=userId]').getValue();
		var pass = formPanel.down('textfield[name=pwrd]').getValue();

		if (formPanel.isValid()) {
			var encrypted = this.encryptData(pass);
			var me = this;
			Ext.Ajax.request({
				url : 'loginController/login',
				jsonData : formPanel.getValues(),
				jsonData : {'userId':user,'password':encrypted},
				method : 'POST',
				success : function(conn, response, options, eOpts) {
					var result = Ext.JSON.decode(conn.responseText, true); // #1
					if (!result) {
						result = {};
						result.loginSuccess = false;
						result.errorMessage = conn.responseText;
					}

					if (result.passwordChange == true || result.loginSuccess) {
						me.getView().destroy();

						// Add the Change Password
						Ext.widget('change-password');
						Ext.ComponentQuery.query('#displayUserId')[0].setValue(Ext.util.Format.ellipsis(user, 25, false));
						Ext.ComponentQuery.query('#displayPassword')[0].setValue(Ext.util.Format.ellipsis(pass, 25, false));
						if (result.lastPasswordUpdatedDate == null) {
							Ext.ComponentQuery.query('#isChangePasswordItemId')[0].setDisabled(Ext.util.Format.ellipsis(true, 25, false));
						}
						if (result.securityQuestionId1 == null || result.securityQuestionId1 == 0) {
							Ext.ComponentQuery.query('#isChangeSecurityQuestionsItemId')[0].setDisabled(Ext.util.Format.ellipsis(true, 25, false));
						} else {
							Ext.ComponentQuery.query('#isChangeSecurityQuestionsItemId')[0].setValue(Ext.util.Format.ellipsis(false, 25, false));
						}
					} else if (result.loginSuccess == false) {
						Ext.Msg.show({
							title : 'Error',
							msg : result.errorMessage,
							icon : Ext.Msg.ERROR,
							buttons : Ext.Msg.OK
						});
					} else if (result.systemDown == true) {
						Ext.Msg.show({
							title : 'Error',
							msg : result.systemMessage,
							icon : Ext.Msg.ERROR,
							buttons : Ext.Msg.OK
						});
					}
				},
				failure : function(conn, response, options, eOpts) {

					Ext.Msg.show({
						title : 'Error',
						msg : 'Invalid username or password',
						icon : Ext.Msg.ERROR,
						buttons : Ext.Msg.OK
					});
				}
			});

		}
	},

	onForgetPasswordClick : function() {
		var formPanel = this.lookupReference('loginform');
		var user = formPanel.down('textfield[name=userId]');
		if (user.isValid()) {
			this.generateForgotPwdLink(user.getValue());
		}
	},
	generateForgotPwdLink : function(userId) {
		Ext.Msg.show({
			title : 'Message',
			msg : 'A reset password link has been sent to your registered email',
			icon : Ext.Msg.INFO,
			buttons : Ext.Msg.OK
		});
		var encryptedUserId = this.encryptData(userId);
		Ext.Ajax.request({
			url : 'loginController/generateUpdatePwdLink',
			jsonData : {'userId':encryptedUserId},
			method : 'POST',
			success : function(conn, response, options, eOpts) {
				console.log("Email sent");
			},
			failure : function(conn, response, options, eOpts) {
				console.log("Email sent fail");
			}
		});
	}

});