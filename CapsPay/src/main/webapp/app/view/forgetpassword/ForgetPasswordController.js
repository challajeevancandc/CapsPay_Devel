/**
 * Forget Password Controller
 * @author svangara
 */


Ext.define('CapsPay.view.forgetpassword.ForgetPasswordController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.forgetpassword',
    
    onCancelButtonClick : function() {
		var me = this;
		me.getView().destroy();
		// Add the Change Password
		Ext.widget('login');
	},
	
	onForgetPasswordButtonClick: function(button, e, options) {
        var forgetPasswordFormPanel = this.lookupReference('forgetPasswordForm');
    	if (forgetPasswordFormPanel.isValid()) {
    		var me=this;
    		var forgetPasswordForm = forgetPasswordFormPanel.getValues(); 
    		forgetPasswordForm.userId = this.lookupReference('fpUserId').getValue();

    	    Ext.Ajax.request({
    	        url: 'loginController/forgetPassword',
	    	    method: 'POST',
	    	    jsonData: forgetPasswordForm,
	    	    success : function(conn, response, options, eOpts) {
					var result = Ext.JSON.decode(conn.responseText, true); // #1
					/*if (!result) { 
						result = {};
						result.loginSuccess = false;
						result.errorMessage = conn.responseText;
					}

					if (result.loginSuccess) { 
						// Remove Login Window
						me.getView().destroy();
											
						
					} */
					me.getView().destroy();
					Ext.widget('login');
					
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
    }

});