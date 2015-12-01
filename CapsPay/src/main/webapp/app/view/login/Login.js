/**
 * Login Window
 * @author svangara
 */

Ext.define('CapsPay.view.login.Login', {
	extend : 'Ext.window.Window',
	xtype : 'login',
	requires : [ 'CapsPay.view.login.LoginController', 'Ext.form.Panel' ],
	controller : 'login',
	//           bodyPadding: 10,
	title : 'CapsPay Login',
	closable : false,
	autoShow : true,
	draggable : true,
	resizable : false,
	width : 350,
	maxWidth:500,
	border : false,
	items : [ {
		xtype : 'form',
		fieldDefaults : {
			labelSeparator : ''
		},
		bodyPadding : 10,
		border : false,
		layout : 'anchor',
		reference : 'loginform',
		items : [ {
			xtype : 'textfield',
			name : 'userId',
			anchor : '100%',
			fieldLabel : 'UserId',
			allowBlank : false,
			tabIndex : 1,
			listeners : {
				specialkey : 'onEnterClick'
			}
		}, {
			xtype : 'textfield',
			name : 'password',
			anchor : '100%',
			inputType : 'password',
			fieldLabel : 'Password',
			allowBlank : false,
			tabIndex : 1,
			listeners : {
				specialkey : 'onEnterClick'
			}
		} ]
	} ],
	
	buttons : [ {
		xtype : 'button',
		formBind : true,
		text : "Login",
		itemId : 'submit',
		tabIndex : 3,
		listeners : {
			click : 'onLoginButtonClick'
		}
	}, {
		xtype : 'button',
		text : 'Change Password',
		formBind : true,
		tabIndex : 4,
		listeners : {
			click : 'onChangePasswordButtonClick'
		}
	} ],
	dockedItems: [{
	    xtype: 'toolbar',
	    dock: 'bottom',
	    id : 'forgetpassword',
	    items: ['->',
	        { 
	        	xtype : 'button',
	        	html : '<div style="color: #0000FF; text-decoration: underline; cursor: pointer;">Forgot Password</div>',
	        	id : 'forgetpasswordButton',
	        	tabIndex : 5,
	        	listeners : {
	        		click : 'onForgetPasswordClick'
	        	}
			}
	    ]
	}]
	
});