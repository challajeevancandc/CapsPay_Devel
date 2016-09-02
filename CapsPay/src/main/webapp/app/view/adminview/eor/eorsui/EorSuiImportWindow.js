Ext.define('CapsPay.view.adminview.eor.eorsui.EorSuiImportWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.adminview.eor.eorsui.EorSuiImportWindowController', 'CapsPay.view.adminview.eor.eorsui.EorSuiImportStore'],
	controller : 'eor-eorsui-eorsuiimportwindowcontroller-viewctrl',
	xtype : 'eorSuiImportWindow',
	gridReference : 'eorSuiImportGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Import Eor Sui',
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
		xtype : 'grid',
		reference : 'eorSuiImportGrid',
		flex : 1,
		autoScroll : true,

		store : Ext.create('CapsPay.view.adminview.eor.eorsui.EorSuiImportStore'),

		columns : [{
			xtype : 'rownumberer',
			minWidth : 45,
			resizable : true
		}, {
			text : 'Eor Sui Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'eorSuiId'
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
			dataIndex : 'includeOtherStateSuiWagesInYtd'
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