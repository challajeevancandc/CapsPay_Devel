/**
 * Client - Client Salesperson form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientsalesperson.ClientSalespersonForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm','Ext.form.field.Date' ],
	xtype : 'client-clientsalespersonform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 120,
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
		fieldLabel : 'ClientSalespersonId',
		hidden : true,
		name : 'clientSalespersonId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Salesperson',
		bind : {
			store : '{salespersonComboList}'
		},
		listConfig : {
			minWidth : 300
		},
		maxWidth : 350,
		allowBlank : false,
		forceSelection : true,
		valueField : 'salespersonId',
		displayField : 'name',
		queryMode : 'local',
		name : 'salespersonId',
		listeners : {
			select : 'onSalespersonSelect'
		}
	}, {
		xtype : 'textfield',
		fieldLabel : 'Salesperson Code',
		maxWidth : 230,
		hidden : true,
		reference : 'txtSalespersonCode',
		name : 'salespersonCode'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Rate Year 1',
		maxWidth : 230,
		maxLength : 9,
		decimalPrecision : 2,
		minValue : 0,
		allowBlank : false,
		name : 'rateYear1'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Rate Year 2',
		maxWidth : 230,
		maxLength : 9,
		decimalPrecision : 2,
		minValue : 0,
		allowBlank : false,
		name : 'rateYear2'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Rate Year 3',
		maxWidth : 230,
		maxLength : 9,
		decimalPrecision : 2,
		minValue : 0,
		allowBlank : false,
		name : 'rateYear3'
	}, {
		xtype : 'datefield',
		fieldLabel : 'Effective Date',
		maxWidth : 230,
		format : Helper.getDefaultDateFormat(),
		allowBlank : false,
		name : 'effectiveDate'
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