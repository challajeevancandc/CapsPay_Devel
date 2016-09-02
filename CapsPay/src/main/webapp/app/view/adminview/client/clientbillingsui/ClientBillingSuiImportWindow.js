Ext.define('CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiImportWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.adminview.client.clientbillingsui.ClientBillingsuiImportWindowController', 'CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiImportStore'],
	controller : 'client-clientbillingsui-clientbillingsuiimportwindowcontroller-viewctrl',
	xtype : 'clientBillingSuiImportWindow',
	gridReference : 'clientBillingSuiImportGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Import Client Billing Sui',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'filefield',
		fieldLabel : 'Choose file',
		labelWidth : 90,
		margin : '10 0 0 10',
		name : 'importFileField',
		width : '90%',
		allowBlank : false,
		regex : /(.)+((\.xls)|(\.xlsx)|(\.csv)(\w)?)$/i,
		regexText : 'Only excel files are accepted',
		buttonText : 'Choose File...',
		reference : 'importFileRef',
		listeners : {
			change : 'onFileChange'
		}
	}, {
    	xtype: 'textfield',
    	fieldLabel : 'eor Id',
    	labelWidth : 90,
    	hidden : true,
        reference : 'eorIdRef'
    }, {
    	xtype: 'textfield',
    	fieldLabel : 'client Id',
    	labelWidth : 90,
    	hidden : true,
        reference : 'clientIdRef'
    },{
		xtype : 'grid',
		reference : 'clientBillingSuiImportGrid',
		flex : 1,
		autoScroll : true,

		store : Ext.create('CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiImportStore'),

		columns : [{
			xtype : 'rownumberer',
			minWidth : 45,
			resizable : true
		}, {
			text : 'Client Billing Sui Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'clientBillingSuiId'
		}, {
			text : 'State',
			minWidth : 100,
			dataIndex : 'state'
		}, {
			text : 'Rate',
			minWidth : 150,
			dataIndex : 'rate'
		}, {
			text : 'Year',
			minWidth : 100,
			dataIndex : 'year'
		}, {
			text : 'Effective Date',
			minWidth : 120,
			dataIndex : 'effectiveDate'
		}, {
			text : 'Include Other States',
			minWidth : 150,
			dataIndex : 'isIncludeOtherStateSuiWagesInYtd'
		}]
	}

	],
	bbar : ['->', {
		xtype : 'button',
		text : 'Upload',
		disabled : true,
		reference : 'uploadBtn',
		handler : 'uploadTemplateFile'
	}, {
		xtype : 'button',
		text : 'Cancel',
		handler : 'onCancelClicked'
	}]
});