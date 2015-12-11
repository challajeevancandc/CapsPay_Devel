/**
 * Login Window
 * @author svangara
 */

Ext.define('CapsPay.view.forgetpassword.ForgetPassword', {
	extend : 'Ext.window.Window',
	xtype : 'forget-password',
	requires : ['Ext.form.Panel', 'CapsPay.view.forgetpassword.ForgetPasswordController'],
	controller : 'forgetpassword',
	//           bodyPadding: 10,
	title : 'Reset your Password',
	closable : false,
	autoShow : true,
	draggable : true,
	resizable : false,
	//width : '25%',
//	maxWidth:650,
	width : 500,
	height : 200,
	border : false,
	items : [ {
		xtype : 'form',
		border : false,
		reference : 'forgetPasswordForm',
		bodyPadding : 5,
		defaults : {
			labelSeparator : '',
			labelWidth : 130
		},
		items : [
				{
					xtype : 'displayfield',
					fieldLabel : 'User ID',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					cls : 'displayfieldCls',
					reference : 'fpUserId',
					itemId : 'displayUserId',
					name : 'userId'
				},
				{
					xtype : 'label',
					html : "<br>To reset your password, answer the Security questions:"
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Security Question',
					valueField : 'securityQuestionId',
					displayField : 'securityQuestion',
					queryMode : 'local',
					forceSelection : true,
					anchor : '75%',
					maxWidth:600,
					margin : '5 0 0 0',
					reference : 'securityQuestionCmb',
					store :{
						fields: ['securityQuestionId', 'securityQuestion'],
		    			autoLoad : false,
		    			autoDestroy : true,
		    			proxy : {
		    				type : 'ajax',
		    				url : 'loginController/getSecurityQuestionsForUser',
		    				reader : {
		    					type : 'json',
		    					rootProperty : ''
		    				}
		    			}
				    },
					name : 'securityQuestionId'
				}, {
					xtype : 'textfield',
					fieldLabel : 'Security Answer',
					margin : '5 0 0 0',
					anchor : '75%',
					maxWidth:600,
					reference : 'txtSecurityAnswer',
					name : 'securityAnswer'
				}
				]
		}
		],
	buttons : [ {
		xtype : 'button',
		formBind : true,
		text : "Reset Password",
		itemId : 'submit',
		listeners : {
			click : 'onForgetPasswordButtonClick'
		}
	}, {
		xtype : 'button',
		formBind : true,
		text : "Cancel",
		listeners : {
			click : 'onCancelButtonClick'
		}
	} ]
});