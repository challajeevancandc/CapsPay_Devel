/**
 * Login Window
 * @author svangara
 */

Ext.define('CapsPay.view.changepassword.ChangePassword', {
	extend : 'Ext.window.Window',
	xtype : 'change-password',
	requires : ['Ext.form.Panel', 'CapsPay.view.changepassword.ChangePasswordController', 'CapsPay.store.SystemSecurityQuestion', 'CapsPay.model.common.ChangePassword'],
	controller : 'changepassword',
	//           bodyPadding: 10,
	title : 'Change your Password',
	closable : false,
	autoShow : true,
	draggable : true,
	resizable : false,
	//width : '25%',
//	maxWidth:500,
	width : 650,
	height : 510,
	border : false,
	items : [ {
		xtype : 'form',
		border : false,
		reference : 'changePasswordForm',
		bodyPadding : 5,
		defaults : {
			labelSeparator : '',
			labelWidth : 150
		},
		items : [
				{
					xtype : 'displayfield',
					fieldLabel : 'User ID',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					cls : 'displayfieldCls',
					reference : 'userId',
					itemId : 'displayUserId',
					name : 'userId'
				},
				{
					xtype : 'textfield',
					fieldLabel : 'Current Password',
					margin : '5 0 0 0',
					width : '47%',
					maxWidth:400,
					inputType : 'password',
					allowBlank : false,
					reference : 'txtCurrentPassword',
					itemId : 'displayPassword',
					name : 'currentPassword'
				},
				{
					xtype : 'checkbox',
					inputValue : true,
					uncheckedValue : false,
					fieldLabel : 'Change Password',
					margin : '10 0 0 0',
					anchor : '40%',
					maxWidth:300,
					checked : true,
					itemId : 'isChangePasswordItemId',
					reference : 'isChangePasswordCb',
					name : 'isChangePassword',
					listeners : {
						change : 'onPasswordChangeClick'
					}
				},
				{
					xtype : 'fieldcontainer',
					reference : 'resetPasswordFields',
					defaults : {
						labelSeparator : '',
						labelWidth : 150
					},
					items : [
							{
								xtype : 'box',
								hidden : false,
								autoEl : {
									tag : 'hr'
								}
							},
							{
								xtype : 'label',
								html : "<br>To reset your password, enter your new password choice:"
							},
							{
								xtype : 'fieldcontainer',
								layout : 'hbox',
								items : [{
								xtype : 'textfield',
								labelWidth : 150,
								fieldLabel : 'New Password',
								margin : '5 0 0 0',
								width : '50%',
								maxWidth : 583,
								inputType : 'password',
								vtype : 'password',
								maxLength : 16,
								id : 'newPassword',
								reference : 'txtNewPassword',
								name : 'newPassword'
							},{
								xtype : 'image',
								width : 17,
								id : 'infoToolTip',
								src : '../CapsPay/resources/images/Info.png',//Helper.getTooltip(),
								listeners : {
								       render: function(p) {
								            var theElem = p.getEl();
								            var theTip = Ext.create('Ext.tip.Tip', {
								                html: '<b>New Password Requirements</b><br>It should be at least 8 Characters<br>It should have at least 1 Uppercase and 1 Lowercase letter<br>It should have at least 1 number and 1 special character',
								                margin: '10 0 0 20',
								                shadow: false
								            });
								           
								            p.getEl().on('mouseover', function(){
								                theTip.showAt(theElem.getX(), theElem.getY());
								            });
								           
								            p.getEl().on('mouseleave', function(){
								                theTip.hide();
								            });
								        }
								}
							}]},
							{
								xtype : 'textfield',
								fieldLabel : 'Confirm Password',
								margin : '5 0 0 0',
								width : '50%',
								maxWidth : 300,
								maxLength : 16,
								vtype : 'matchPassword',
								initialPassField : 'newPassword',
								inputType : 'password',
						        autoFitErrors: false,
						        reference : 'txtConfirmNewPassword',
								name : 'confirmNewPassword'
							}]
				},
				{
					xtype : 'box',
					hidden : false,
					autoEl : {
						tag : 'hr'
					}
				}, 
				{
					xtype : 'checkbox',
					inputValue : true,
					uncheckedValue : false,
					fieldLabel : 'Setup Security Questions',
					checked : true,
					margin : '10 0 0 0',
					anchor : '40%',
					maxWidth:300,
					itemId : 'isChangeSecurityQuestionsItemId',
					reference : 'isChangeSecurityQuestionsCb',
					name : 'isChangeSecurityQuestions',
					listeners : {
						change : 'onSetupSecurityQuestionsClick'
					}
				},
				/*{
					xtype : 'fieldcontainer',
					layout : {
						type : 'hbox',
						pack:'center'
					},
					items : [ {
						xtype : 'label',
						labelStyle : 'font-weight:bold;',
						text : 'OR'
					} ]
				},*/
				{
					xtype : 'label',
					html : "Setting up security questions will allow you to reset your password in the future."
				},
 				{
					xtype : 'fieldcontainer',
					reference : 'securityQuestionFields',
					anchor : '100%',
					defaults : {
						labelSeparator : '',
						labelWidth : 150
					},
					items : [ {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Security Question 1',
						valueField : 'securityQuestionId',
						displayField : 'securityQuestion',
						queryMode : 'local',
						forceSelection : true,
						width : '70%',
						maxWidth : 600,
						margin : '5 0 0 0',
						reference : 'cmbSecurityQuestionId1',
						name : 'securityQuestionId1',
						store: {
					        type: 'systemSecurityQuestion'
					    }
					}, {
						xtype : 'textfield',
						fieldLabel : 'Security Answer 1',
						margin : '5 0 0 0',
						width : '70%',
						maxWidth : 600,
						reference : 'txtSecurityAnswer1',
						name : 'securityAnswer1'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Security Question 2',
						valueField : 'securityQuestionId',
						displayField : 'securityQuestion',
						queryMode : 'local',
						forceSelection : true,
						width : '70%',
						maxWidth : 600,
						margin : '5 0 0 0',
						reference : 'cmbSecurityQuestionId2',
						name : 'securityQuestionId2',
						store: {
					        type: 'systemSecurityQuestion'
					    }
					}, {
						xtype : 'textfield',
						fieldLabel : 'Security Answer 2',
						margin : '5 0 0 0',
						width : '70%',
						maxWidth : 600,
						reference : 'txtSecurityAnswer2',
						name : 'securityAnswer2'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Security Question 3',
						valueField : 'securityQuestionId',
						displayField : 'securityQuestion',
						queryMode : 'local',
						forceSelection : true,
						width : '70%',
						maxWidth : 600,
						margin : '5 0 0 0',
						reference : 'cmbSecurityQuestionId3',
						name : 'securityQuestionId3',
						store: {
					        type: 'systemSecurityQuestion'
					    }
					}, {
						xtype : 'textfield',
						fieldLabel : 'Security Answer 3',
						margin : '5 0 0 0',
						width : '70%',
						maxWidth : 600,
						reference : 'txtSecurityAnswer3',
						name : 'securityAnswer3'
					} ]
				}
				]
		}

		],
	buttons : [ {
		xtype : 'button',
		formBind : true,
		text : "Save",
		itemId : 'submit',
		listeners : {
			click : 'onChangePasswordButtonClick'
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