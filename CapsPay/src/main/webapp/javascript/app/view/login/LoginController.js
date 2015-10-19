/**
 * Login Controller
 * @author svangara
 */


Ext.define('CapsPay.view.login.LoginController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.login',
    onLoginButtonClick: function(button, e, options) {
        var formPanel = this.lookupReference('loginform');
        var user = formPanel.down('textfield[name=userId]').getValue();
        var pass = formPanel.down('textfield[name=password]').getValue();
    	
    	if (formPanel.getForm().isValid()) {
    		var me=this;
    	    Ext.Ajax.request({
    	        url: 'loginController/login',
    	        jsonData: formPanel.getValues(),
	    	    method: 'POST',
	    	    success : function(conn, response, options, eOpts) {

					var result = Ext.JSON.decode(conn.responseText, true); // #1

					if (!result) { 
						result = {};
						result.loginSuccess = false;
						result.errorMessage = conn.responseText;
					}

					if (result.loginSuccess) { 

						// Remove Login Window
						me.getView().destroy();
						// Add the main view to the viewport
						Ext.widget('app-main');
						// Display login user
						Ext.ComponentQuery.query('#loggedInUserDisplayLbl')[0].setText(Ext.util.Format.ellipsis(user, 25, false));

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
						msg : result.errorMessage,
						icon : Ext.Msg.ERROR,
						buttons : Ext.Msg.OK
					});
				}
	    	     
	    	    });
    	    
    	}
    },
    onChangePasswordButtonClick:function(){
    	Ext.Msg.alert('Change Password button click');
    }

});