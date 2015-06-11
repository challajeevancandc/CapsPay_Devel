/**
 * Login Controller
 * @author svangara
 */


Ext.define('CapsPay.view.login.LoginController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.login',

    init: function(application) {
        this.control({
            "login form button#submit": {       
                click: this.onButtonClickSubmit 
                },
            
        });
    },

    onButtonClickSubmit: function(button, e, options) {
        console.log('login submit');
        var formPanel = button.up('form'),
        login = button.up('login'),
        user = formPanel.down('textfield[name=userid]').getValue(),
        pass = formPanel.down('textfield[name=password]').getValue();
    	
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
//    	        Ext.Msg.alert('JSON Data', 'Username is: ' + json[0].userid);      
    	    	
    	    	sessionStorage.setItem("CapsPayLoggedIn", true);

    	    	// Remove Login Window
    	    		me.getView().destroy();
    	    	
  	    	        // Add the main view to the viewport
    	    	        Ext.widget('app-main');
    	      },
    	      failure: function(result, request) {
    	        Ext.Msg.alert('Error', 'Invalid Userid or password');
    	      } 
    	    });
    	    
    	}
    },    

    
    

});