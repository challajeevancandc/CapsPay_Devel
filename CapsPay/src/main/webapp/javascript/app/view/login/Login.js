/**
* Login Window
* @author svangara
*/

Ext.define('CapsPay.view.login.Login', {
    extend: 'Ext.window.Window',
    xtype: 'login',
    requires: [
               'CapsPay.view.login.LoginController',
               'Ext.form.Panel'
           ],
           controller: 'login',
//           bodyPadding: 10,
           title: 'CapsPay Login',
           closable: false,
           autoShow: true,
           draggable:true,
           resizable:false,
           width:'25%',
           border:false,
           items: [{
               xtype: 'form',
               bodyPadding: 10,
               border:false,
               layout:'anchor',
               reference: 'loginform',
               items: [{
                   xtype: 'textfield',
                   name: 'userid',
                   anchor: '100%',
                   fieldLabel: 'UserId',
                   allowBlank: false
               }, {
                   xtype: 'textfield',
                   name: 'password',
                   anchor: '100%',
                   inputType: 'password',
                   fieldLabel: 'Password',
                   allowBlank: false
               }
               ]
           }],
           buttons: [{
        	   xtype: 'button',
               formBind: true,
               text: "Login",
               itemId: 'submit',
               listeners:{
            	   click:'onLoginButtonClick'
               }
           },
           {
        	   xtype: 'button',
               text: 'Change Password',
               formBind: true,
               listeners:{
            	   click:'onChangePasswordButtonClick'
               }
           }
           ]
});