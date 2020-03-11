/**
 * Forget Password Controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.forgetpassword.ForgetPasswordController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.forgetpassword',

	onCancelButtonClick : function() {
		var me = this;
		me.getView().destroy();
		// Add the Change Password
		Ext.widget('login');
	},

	onForgetPasswordButtonClick : function(button, e, options) {
		var forgetPasswordFormPanel = this.lookupReference('forgetPasswordForm');
		if (forgetPasswordFormPanel.isValid()) {
			var me = this;
			var forgetPasswordForm = forgetPasswordFormPanel.getValues();
			forgetPasswordForm.userId = me.lookupReference('fpUserId').getValue();
			forgetPasswordForm.securityQuestionId = me.lookupReference('fpsecurityQuestionId').getValue();
			forgetPasswordForm.securityQuestion = me.lookupReference('fpsecurityQuestion').getValue();
			forgetPasswordForm.isOktaExternal = window.isExternal; 

			Ext.Ajax.request({
				url : 'loginController/forgetPassword',
				method : 'POST',
				jsonData : forgetPasswordForm,
				success : function(conn, response, options, eOpts) {
					var result = Ext.JSON.decode(conn.responseText, true); // #1

					if (result) {
						Ext.Msg.show({
							title : 'Success',
							msg : 'Your password was reset successfully. One Time Password sent to your mail.',
							buttons : Ext.Msg.OK,
							// icon : Ext.Msg.Error,
							fn : function(btn) {
								me.getView().destroy();
								// Open login window
								
								var url = window.location.href;
								location.href=url.split("forgotPassword")[0];
							}
						});
					} else {
						Ext.Msg.show({
							title : 'Failed',
							msg : 'Your password reset has failed.',
							buttons : Ext.Msg.OK,
							icon : Ext.Msg.ERROR,
							fn : function(btn) {
								me.getView().destroy();
								// Open login window
								//Ext.widget('login');
								
							}
						});
					}

				},
				failure : function(conn, response, options, eOpts) {

					Ext.Msg.show({
						title : 'Error',
						msg : 'Invalid UserId',
						icon : Ext.Msg.ERROR,
						buttons : Ext.Msg.OK
					});
				}
			});

		}
	}

});