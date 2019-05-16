Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsImportWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsImportWindowController', 'CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsImportWindowImportStore'],
	controller : 'setup-costgroupdetails-costgroupdetailsimportwindowcontroller-viewctrl',
	xtype : 'costGroupDetailsImportWindow',
	gridReference : 'costGroupDetailsImportGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Import Cost Group Details  ( Please ensure the Excel file: Columns are Text formatted before Importing.)  ',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'filefield',
		fieldLabel : 'Choose file',
		labelWidth : 90,
		margin : '10 0 0 20',
		name : 'importFileField',
		width : '100%',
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
    	fieldLabel : 'Cost Code Id',
    	labelWidth : 90,
    	hidden : true,
        reference : 'costCodeDetailRef'
    },{
    	xtype: 'textfield',
    	fieldLabel : 'Cost group raw value',
    	labelWidth : 90,
    	hidden : true,
        reference : 'costCodeDetailRawValueRef'
    }, {
    	xtype: 'textfield',
    	fieldLabel : 'Account Type',
    	labelWidth : 90,
    	hidden : true,
        reference : 'accountTypeDspFieldRef'
    },{
    	xtype: 'textfield',
    	fieldLabel : 'eorId',
    	labelWidth : 90,
    	hidden : true,
        reference : 'eorCmbRef'
    },{
		xtype : 'grid',
		reference : 'costGroupDetailsImportGrid',
		flex : 1,
		autoScroll : true,

		store : Ext.create('CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsImportWindowImportStore'),

		columns : [{
			xtype : 'rownumberer',
			minWidth : 60,
			resizable : true
		}, {
			text : 'Cost Group',
			minWidth : 200,
			dataIndex : 'costGroup'
		}, {
			text: 'AICP#',
	    	minWidth : 200,
	    	dataIndex : 'tk1Value'
	    }, {
			text : 'Description',
			minWidth : 300,
			dataIndex : 'description'
		}, {
			text : 'Category',
			minWidth : 200,
			dataIndex : 'categoryType'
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