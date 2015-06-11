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
           bodyPadding: 10,
           title: 'CapsPay Login',
           closable: false,
           autoShow: true,
           width:'25%',
//           margin:'5 5 0 5',
           
           align:'center',
           items: {
               xtype: 'form',
               border:false,
               anchor: '100%',
               reference: 'loginform',
               items: [{
                   xtype: 'textfield',
                   name: 'userid',
                   fieldLabel: 'UserId',
                   allowBlank: false
               }, {
                   xtype: 'textfield',
                   name: 'password',
                   inputType: 'password',
                   fieldLabel: 'Password',
                   allowBlank: false
               }
               ],

               buttons: [{
            	   xtype: 'button',
                   formBind: true,
                   text: "Login",
                   itemId: 'submit'
               },
               {
            	   xtype: 'button',
                   text: 'Change Password',
                   formBind: true
               }
               ]
           }
});