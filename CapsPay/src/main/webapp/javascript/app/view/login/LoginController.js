/**
 * Login Controller
 * @author svangara
 */


Ext.define('CapsPay.view.login.LoginController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.login',
    onLoginButtonClick: function(button, e, options) {
        var formPanel = this.lookupReference('loginform');
        var user = formPanel.down('textfield[name=userid]').getValue();
        var pass = formPanel.down('textfield[name=password]').getValue();
    	
    	if (formPanel.getForm().isValid()) {
    		var me=this;
    	    Ext.Ajax.request({
    	        url: CapsPay.util.Helper.getServicePath()+'Login.json',
    	        params: {
    	            userid: user,
    	            password: pass
    	        },
    	    method: 'GET',
    	    success: function(result, request) {
    	    	var json = Ext.decode(result.responseText);
    	    	sessionStorage.setItem("CapsPayLoggedIn", true);
    	    	// Remove Login Window
    	    		me.getView().destroy();
    	        // Add the main view to the viewport
	    	        Ext.widget('app-main');
	    	    	//Display login user
	    	    	Ext.ComponentQuery.query('#loggedInUserDisplayLbl')[0].setText(Ext.util.Format.ellipsis(user,25,false));
    	      },
    	      failure: function(result, request) {
    	        Ext.Msg.alert('Error', 'Invalid Userid or password');
    	      } 
    	    });
    	    
    	}
    },
    onChangePasswordButtonClick:function(){
    	Ext.Msg.alert('Change Password button click');
    }

});