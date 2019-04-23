Ext.define('CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodeImportWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodeImportWindowController', 'CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodeImportStore'],
	controller : 'rules-sicktimezipcodes-sicktimezipcodeimportwindowcontroller-viewctrl',
	xtype : 'sickTimeZipCodeImportWindow',
	gridReference : 'sickTimeZipCodeImportGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Import Sick Time Zip Codes',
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
    	fieldLabel : 'Sick Time Accrual Rule Id',
    	labelWidth : 90,
    	hidden : true,
        reference : 'sickTimeAccrualRuleIdRef'
    }, {
    	xtype: 'hiddenfield',
    	fieldLabel : 'Sick Time Accrual Rule Name',
    	labelWidth : 90,
        reference : 'sickTimeAccrualRuleNameRef'
    }, {
		xtype : 'grid',
		reference : 'sickTimeZipCodeImportGrid',
		flex : 1,
		autoScroll : true,

		store : Ext.create('CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodeImportStore'),

		columns : [{
			xtype : 'rownumberer',
			minWidth : 45,
			resizable : true
		}, {
			text : 'Sick Time Zip Code Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'sickTimeZipCodeId'
		}, {
			text : 'Sick Time Accrual Rule Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'sickTimeAccrualRuleId'
		}, {
			text : 'Zip Code From',
			minWidth : 100,
			flex : 1,
			dataIndex : 'zipCodeFrom'
		}, {
			text : 'Zip Code To',
			minWidth : 100,
			flex : 1,
			dataIndex : 'zipCodeTo'
		} , {
			text : 'Sick Rule Name',
			minWidth : 100,
			flex : 1,
			dataIndex : 'sickRuleName'
		}]
	}],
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