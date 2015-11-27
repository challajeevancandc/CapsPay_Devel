/**
 * Country model
 * @author kshahu
 */

Ext.define('CapsPay.model.common.ChangePassword',{
	extend:'Ext.data.Model',
//	idProperty : 'id',
	
	fields:[
//	        {
//	        	name : 'id',
//	        	defaultValue : 0,
//	        	type : 'int'
//	        },
			{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'currentPassword',
				type : 'string'
			},
			{
				name : 'newPassword',
				type : 'string'
			},
			{
				name : 'confirmNewPassword',
				type : 'string'
			},
			{
				name : 'isChangePassword',
				type : 'boolean'
			},
			{
				name : 'isChangeSecurityQuestions',
				type : 'boolean'
			},
			{
				name : 'securityQuestionId1',
				type : 'int'
			},
			{
				name : 'securityQuestionId2',
				type : 'int'
			},
			{
				name : 'securityQuestionId3',
				type : 'int'
			},
			{
				name : 'securityAnswer1',
				type : 'string'
			},
			{
				name : 'securityAnswer2',
				type : 'string'
			},
			{
				name : 'securityAnswer3',
				type : 'string'
			},
			{
				name : 'errorMessage',
				type : 'string'
			}
	        ]
});