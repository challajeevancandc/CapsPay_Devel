/**
 * Change Password Controller
 * @author svangara
 */


Ext.define('CapsPay.view.changepassword.ChangePasswordController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.changepassword',
    
	onCancelButtonClick : function() {
		var me = this;
		me.getView().destroy();
		// Add the Change Password
		Ext.widget('login');
	},
	onPasswordChangeClick : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('resetPasswordFields').show();
		} else {
			me.lookupReference('resetPasswordFields').hide();
		}
	},
	
	onSetupSecurityQuestionsClick : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('securityQuestionFields').show();
		} else {
			me.lookupReference('securityQuestionFields').hide();
		}
	},
	changePasswordValid : function() {
		var me = this;
		var isChangeSecurityQuestionsCb = me.lookupReference('isChangeSecurityQuestionsCb').getValue();
		var isChangePasswordCb = me.lookupReference('isChangePasswordCb').getValue();
		
		var cmbSecurityQuestionId1 = me.lookupReference('cmbSecurityQuestionId1').getValue();
		var cmbSecurityQuestionId2 = me.lookupReference('cmbSecurityQuestionId2').getValue();
		var cmbSecurityQuestionId3 = me.lookupReference('cmbSecurityQuestionId3').getValue();
		
		if (isChangePasswordCb) {
			if ((me.lookupReference('txtNewPassword').getValue() == '') 
					|| (me.lookupReference('txtConfirmNewPassword').getValue() == '')) {
				Helper.showMessage('Error','New Password and Confirm Password should not be empty.',null,Ext.MessageBox.ERROR);
				return false;
			}
			
			var regExp = /((?=.*\d)(?=.*[A-Z])(?=.*[a-z])(?=.*\W).{8,16})/;
			if(!regExp.test(me.lookupReference('txtNewPassword').getValue())) {
				Helper.showMessage('Error', "New Password must contain atleast 1 Lowercase/Uppercase letter, 1 number and 1 special character", null, Ext.MessageBox.INFO);
				return ;
			}
			if ((me.lookupReference('txtNewPassword').getValue()) != (me.lookupReference('txtConfirmNewPassword').getValue())) {
				Helper.showMessage('Error',"You must reenter the new password in the 'Confirm New Password' field",null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((me.lookupReference('txtNewPassword').getValue()) == (me.lookupReference('txtCurrentPassword').getValue())) {
				Helper.showMessage('Error','New password cannot be same as old password.',null,Ext.MessageBox.ERROR);
				return false;
			}
		}
		if (isChangeSecurityQuestionsCb) {
			if ((cmbSecurityQuestionId1 == null) 
					|| (cmbSecurityQuestionId2 == null) 
					|| (cmbSecurityQuestionId3 == null)) {
				Helper.showMessage('Error','Security Questions should not be empty.',null,Ext.MessageBox.ERROR);
				return false;
			} else if ((cmbSecurityQuestionId1 == cmbSecurityQuestionId2)
					|| (cmbSecurityQuestionId2 == cmbSecurityQuestionId3)
					|| (cmbSecurityQuestionId1 == cmbSecurityQuestionId3)) {
				Helper.showMessage('Error','Security Questions should not be repeat.',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((me.lookupReference('txtSecurityAnswer1').getValue() == '') 
					|| (me.lookupReference('txtSecurityAnswer2').getValue() == '') 
					|| (me.lookupReference('txtSecurityAnswer3').getValue() == '')) {
				Helper.showMessage('Error','Security Answers should not be empty.',null,Ext.MessageBox.ERROR);
				return false;
			}
		}
		
		return true;
	},
	
	onChangePasswordButtonClick: function(button, e, options) {
		var me = this;
        var changePasswordFormPanel = this.lookupReference('changePasswordForm');
        var user = me.lookupReference('userId').getValue();
    	if (me.changePasswordValid() && changePasswordFormPanel.isValid()) {
    		var changePasswordForm = changePasswordFormPanel.getValues(); 
    		changePasswordForm.userId = me.lookupReference('userId').getValue();
    		changePasswordForm.isChangePassword = me.lookupReference('isChangePasswordCb').getValue();
    		changePasswordForm.isChangeSecurityQuestions = me.lookupReference('isChangeSecurityQuestionsCb').getValue();

    	    Ext.Ajax.request({
    	        url: 'loginController/changePassword',
	    	    method: 'POST',
	    	    jsonData: changePasswordForm,
	    	    success : function(conn, response, options, eOpts) {
					var result = Ext.JSON.decode(conn.responseText, true); // #1
					if (!result) { 
						result = {};
						result.loginSuccess = false;
						result.errorMessage = conn.responseText;
					}

					if (result.loginSuccess) { 
						Helper.setLoginData(result);
						// store user and header information in local storage
						me.setLocalStorageValue(result);
//						Helper.setLoginUserId(result.securityUserId);
						// for permission
						if(result.userSecurables) {
							Permission.setUserSecurablesList(result.userSecurables);
						}
						if(result.userRoles){
							Permission.setUserRolesList(result.userRoles);
							//Permission.setIsMasterAdmin(Permission.isUserAdmin(result.userRoles));
						}
						if(result.admin){
							Permission.setIsMasterAdmin(result.admin);
						} else {
							Permission.setIsMasterAdmin(false);
						}
						// end 
						// Remove Login Window
						me.getView().destroy();
						Ext.Msg.show({
			    			title : 'Status',
			    			msg : "Change Password Updated Successfully",
			    			buttons : Ext.Msg.OK,
			    			icon : Ext.Msg.INFO,
			    			fn : function(btn) {
			    				Ext.widget('app-main');
			    				// Display login user
								var systemMsg = '<p id="prodMaintenanceMsg" class="capspay marquee"><span>'+result.systemMessage+'</span></p>';
								Ext.ComponentQuery.query('#loggedInUserDisplayLbl')[0].setText(Ext.util.Format.ellipsis(user, 25, false));
								
								
								Ext.Ajax.setDefaultHeaders(
										{
											'securedToken': result.securedToken
										}
								);
								if (result.systemMessage != undefined && result.systemMessage != "") {
									Ext.get('prodMaintenanceMessage').update(systemMsg);
									Ext.Msg.show({
										title : 'Info',
										msg : result.systemMessage,
										icon : Ext.Msg.INFO,
										buttons : Ext.Msg.OK
									});
								}
			    			}
			    		});
						// Add the main view to the viewport
//						Ext.widget('app-main');
						
						
						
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
						msg: 'Invalid username or password',
						icon : Ext.Msg.ERROR,
						buttons : Ext.Msg.OK
					});
				}
	    	    });
    	    
    	}
    },
    
 // setting local storage value
    setLocalStorageValue : function(result){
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
			if(localStorage.getItem('eorId')) {
				localStorage.setItem('eorId', localStorage.getItem('eorId'));
			} else {
				localStorage.setItem('eorId', 0);
			}
			if(localStorage.getItem('clientId')) {
				 localStorage.setItem('clientId', localStorage.getItem('clientId'));
			} else {
				 localStorage.setItem('clientId', 0);
			}
			if(localStorage.getItem('clientName')) {
				 localStorage.setItem('clientName', localStorage.getItem('clientName'));
			} else {
				 localStorage.setItem('clientName', '');
			}
			if(localStorage.getItem('projectId')) {
				 localStorage.setItem('projectId', localStorage.getItem('projectId'));
			} else {
				 localStorage.setItem('projectId', 0);
			}
			if(localStorage.getItem('batchId')) {
				 localStorage.setItem('batchId', localStorage.getItem('batchId'));
			} else {
				 localStorage.setItem('batchId', 0);
			}
			if(localStorage.getItem('batchType')) {
				 localStorage.setItem('batchType', localStorage.getItem('batchType'));
			} else {
				 localStorage.setItem('batchType', '');
			}
		}
    }

});