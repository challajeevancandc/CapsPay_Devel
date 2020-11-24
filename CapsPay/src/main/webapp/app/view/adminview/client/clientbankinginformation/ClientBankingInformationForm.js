/**
 * Client - Client Banking Information form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbankinginformation.ClientBankingInformationForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'client-clientbankinginformationform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 120,
		anchor : '100%',
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'clientBankingInformationId',
		hidden : true,
		reference : 'clientBankingInformationId',
		name : 'clientBankingInformationId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'container',
		layout : 'vbox',
		items : [{
			xtype : 'checkbox',
			fieldLabel : 'Active',
			labelWidth : 120,
			minWidth : 290,
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isActive'
		}, {
			xtype : 'numberfield',
			fieldLabel : 'Order of Payment',
			labelWidth : 120,
			minWidth : 290,
			minValue : 1,
			/*maxValue : 6,*/
			value : 1,
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			reference : 'sequence',
			name : 'sequence'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Bank Name',
			labelWidth : 120,
			minWidth : 290,
			maxLength : 45,
			allowBlank : false,
			reference : 'bankNameField',
			name : 'bankName'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Bank Route',
			labelWidth : 120,
			minWidth : 290,
			maxLength : 9,
			minLength : 8,
			allowBlank : false,
			reference : 'bankRouteField',
			name : 'bankRoute',
			maskType : 'allowNumeric',
			maskRe : /[0-9]/
		}]
	}, {
		xtype : 'container',
		layout : {
			type : 'hbox',
			pack : 'start'
		},
		items : [{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : {
				type : 'vbox',
				pack : 'start'
			},
			defaults : {
				labelWidth : 120,
				labelSeparator : ''
			},
			items : [{
				xtype : 'textfield',
				fieldLabel : 'Bank Account',
				width : 295,
				maxLength : 17,
				allowBlank : false,
				name : 'bankAccount',
				maskRe: /^-?[0-9- ]\d*(\.\d+)?$/
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Limit Amount',
				width : 295,
				reference : 'limitAmount',
				name : 'limitAmount'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : {
				type : 'vbox',
				pack : 'start'
			},
			defaults : {
				labelWidth : 100,
				labelSeparator : ''
			},
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Account Type',
				valueField : 'accType',
				displayField : 'accTypeDesc',
				queryMode : 'local',
				forceSelection : true,
				width : 220,
				margin : '0 0 0 10',
				bind : {
					store : '{accountTypeList}'
				},
				name : 'accountType'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Prenote Status',
				maxWidth : 220,
				margin : '5 0 0 10',
				name : 'preNoteStatus'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelSeparator : ''
			},
			items : [{
				xtype : 'textfield',
				style : 'visibility : hidden',
				submitValue : false,
				margin : '0 0 0 10',
				width : 300
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Prenote Status Date',
				labelWidth : 130,
				width : 300,
				margin : '5 0 0 10',
				name : 'preNoteStatusDate'
			}]
		}]
	}, {
		xtype : 'container',
		layout : {
			type : 'vbox',
			pack : 'start'
		},
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			queryMode : 'local',
			fieldLabel : 'Restrict Bank to this Project',
			valueField : 'projectId',
			displayField : 'projectName',
			minWidth : 525,
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{restrictedBankProjectComboList}'
			},
			reference : 'restrictBankProjectField',
			name : 'restrictBankProjectId'
		},{
			xtype : 'textareafield',
			fieldLabel : 'Comments',
			labelWidth : 120,
			minWidth : 525,
			name : 'comments'
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		}]
	}]

});