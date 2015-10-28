/**
 * Eor - Billing SUI form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm','Ext.form.field.File',
	'Ext.form.field.Checkbox',
	'Ext.form.field.Display','Ext.form.FieldContainer',
	'Ext.container.Container',
	'Ext.layout.container.HBox',
	'Ext.layout.container.Anchor'
	],
	xtype : 'client-clientbillingsuiform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 100,
		anchor : '100%',
		labelSeparator : ''
	},
	defaults : {
		
		maxWidth : 700
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'ClientBillingSuiId',
		hidden : true,
		name : 'clientBillingSuiId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */

	{
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		defaults : {
			labelWidth : 100,
			width : '50%'
		},
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'State',
			bind : {
				store : '{stateList}'
			},
			listConfig : {
				minWidth : 250
			},
			maxWidth : 210,
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			name : 'state'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Include Other State Sui Wages In Ytd',
			margin : '0 0 0 20',
			labelWidth : 230,
			labelAlign : 'left',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 400,
			name : 'isIncludeOtherStateSuiWagesInYtd'
		} ]
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Rate',
		allowBlank : false,
		decimalPrecision : 6,
		maxWidth : 210,
		maxLength : 11,
		maxValue : 999,
		name : 'rate'
	}, {
		xtype : 'datefield',
		fieldLabel : 'Effective Date',
		maxWidth : 210,
		format : Helper.getDefaultDateFormat(),
		name : 'effectiveDate'
	}, {
		xtype : 'fieldcontainer',
		reference : 'fileUpload',
		layout : 'hbox',
		hidden : true,
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'filefield',
			fieldLabel : 'Choose file',
			msgTarget : 'side',
			allowBlank : true,
			buttonText : 'Choose File...',
			maxWidth : 400,
			flex : 1,
			name : 'importFileName'
		}, {
			xtype : 'button',
			text : 'Upload',
			margin : '0 0 0 20',
			handler : 'onUploadBtnClick'
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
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
		} ]
	} ]

});