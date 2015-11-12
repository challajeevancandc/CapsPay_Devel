/**
 * Eor - Billing SUI form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.billingsui.BillingSuiForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm', 'Ext.form.field.File' ],
	xtype : 'eor-billingsuiform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		anchor : '100%',
		maxWidth : 700
	},
	fieldDefaults :{
		labelWidth : 100,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'clientSui Id',
		hidden : true,
		name : 'billingSuiId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */

	{
		xtype : 'fieldcontainer',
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
				minWidth : 200
			},
			maxWidth : 210,
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			name : 'state'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Include Other State SUI Wages In YTD',
			margin : '0 0 0 20',
			labelWidth : 230,
			labelAlign : 'left',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 400,
			name : 'includeOtherStateSuiWagesInYtd'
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
		allowBlank : false,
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
	},{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		defualts:{
			labelSeparator : ''
		},
		items : [ {
			xtype : 'displayfield',
			labelWidth : 100,
			fieldLabel : 'Last updated By'
		},{
			xtype : 'displayfield',
			name : 'updateUser'
		},  {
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