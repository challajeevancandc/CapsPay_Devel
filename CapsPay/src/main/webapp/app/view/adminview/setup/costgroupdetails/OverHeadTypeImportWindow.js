Ext.define('CapsPay.view.adminview.setup.costgroupdetails.OverHeadTypeImportWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.adminview.setup.costgroupdetails.OverHeadTypeImportWindowController', 'CapsPay.view.adminview.setup.costgroupdetails.OverHeadTypeImportWindowImportStore'],
	controller : 'setup-costgroupdetails-overheadtypeimportwindowcontroller-viewctrl',
	xtype : 'overHeadTypeImportWindow',
	gridReference : 'overHeadTypeImportGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Import Over Head Details  ( Please ensure the Excel file: Columns are Text formatted before Importing.)',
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
	},{
    	xtype: 'textfield',
    	fieldLabel : 'Cost group Name',
    	labelWidth : 90,
    	hidden : true,
        reference : 'costCodeDetailRawValueRef'
    }, {
    	xtype: 'textfield',
    	fieldLabel : 'Cost Code Id',
    	labelWidth : 90,
    	hidden : true,
        reference : 'costCodeDetailRef'
    }, {
    	xtype: 'textfield',
    	fieldLabel : 'Account Type',
    	labelWidth : 90,
    	hidden : true,
        reference : 'accountTypeDspFieldRef'
    },{
    	xtype: 'textfield',
    	fieldLabel : 'Category Type',
    	labelWidth : 90,
    	hidden : true,
        reference : 'overheadCategoryTypeCmb'
    },{
    	xtype: 'textfield',
    	fieldLabel : 'Category Type Name',
    	labelWidth : 90,
    	hidden : true,
        reference : 'overheadCategoryTypeNameCmb'
    },{
    	xtype: 'textfield',
    	fieldLabel : 'eorId',
    	labelWidth : 90,
    	hidden : true,
        reference : 'eorCmbRef'
    }, {
		xtype : 'grid',
		reference : 'overHeadTypeImportGrid',
		flex : 1,
		autoScroll : true,

		store : Ext.create('CapsPay.view.adminview.setup.costgroupdetails.OverHeadTypeImportWindowImportStore'),

		columns : [{
			xtype : 'rownumberer',
			minWidth : 45,
			resizable : true
		}, {
			text : 'Cost Group',
			minWidth : 200,
			dataIndex : 'costGroup'
		}, {
			text : 'Category Type',
			minWidth : 200,
			dataIndex : 'categoryType'
		}, {
			text : 'Overhead Type',
			minWidth : 300,
			dataIndex : 'overheadType'
		} , {
			text: 'AICP#',
	    	minWidth : 300,
	    	dataIndex : 'tk1Value'
	    } , {
			text: 'Overhead Type Description',
	    	minWidth : 300,
	    	hidden : true,
	    	dataIndex : 'overheadDescription'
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