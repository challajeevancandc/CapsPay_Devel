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
						// store user and header information in local storage
						me.setLocalStorageValue(result);
						// end 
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
							msg : result.errorMessage,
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
				/*success: function(result, request) {
	    	    	var json = Ext.decode(result.responseText);
	    	    	sessionStorage.setItem("CapsPayLoggedIn", true);
	    	    	 Ext.Msg.alert('Error', 'Password submitted');
	    	    	// Remove Login Window
	    	    		me.getView().destroy();
	    	        // Add the main view to the viewport
		    	        Ext.widget('app-main');
		    	    	//Display login user
		    	    	Ext.ComponentQuery.query('#loggedInUserDisplayLbl')[0].setText(Ext.util.Format.ellipsis(user,25,false));
	    	      },
	    	      failure: function(result, request) {
	    	        Ext.Msg.alert('Error', 'Invalid Userid or password');
	    	      }*/
	    	    });
    	    
    	}
    },
    
    // setting local storage value
    setLocalStorageValue : function(result){
		localStorage.setItem('userId', result.userId);
		localStorage.setItem('securityUserId', result.securityUserId);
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
    },
    onChangePasswordButtonClick:function(){
    	Ext.Msg.alert('Change Password button click');
    }

});