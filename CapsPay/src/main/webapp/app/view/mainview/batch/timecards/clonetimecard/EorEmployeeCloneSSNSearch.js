/**
 * Eor Employee Clone SSN Search window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.timecards.clonetimecard.EorEmployeeCloneSSNSearch', {
	extend : 'Ext.window.Window',
	requires : ['Ext.grid.Panel', 'Ext.window.Window', 'CapsPay.view.mainview.batch.timecards.clonetimecard.EorEmployeeCloneSSNSearchController'],
	controller : 'eoremployeeclonesearch-viewctrl',
	/*viewModel : {
		type : 'eoremployeeclonesearch-viewmodel'
	},*/
	xtype : 'eorEmployeeCloneSearchWindow',
	gridReference : 'eorEmployeeCloneSearchGrid',
	modal : true,
	autoShow : true,
	width : 820,
	height : 500,
	layout : 'fit',
	closable : false,

	title : 'Eor Employee Clone Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'grid',
		reference : 'eorEmployeeCloneSearchGrid',
		itemId : 'eorEmployeeCloneGridItemId',
		title : '',
		flex : 1,
		autoScroll : true,
		
		dockedItems: [{
            weight: 1,
            xtype: 'toolbar',
            dock: 'bottom',
            ui: 'footer',
            items: ['->', {
                iconCls: 'skip-icon',
                text: 'Skip',
                handler: 'onSkipBtnClick'
            },{
                iconCls: 'unions-icon',
                text: 'Clone',
                disabled : true,
                reference : 'cloningSSNRef',
                handler: 'onCloningBtnClick'
            }]
        }],
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Last Name',
			dataIndex : 'lastName',
			width : 120,
			flex : 1
		}, {
			text : 'First Name',
			dataIndex : 'firstName',
			flex : 1,
			width : 110
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
			flex : 1,
			width : 90
		}, {
			text : 'Alternate ID',
			dataIndex : 'alternateEmployeeID',
			flex : 1,
			width : 90
		}, {
			text : 'Employee Type',
			dataIndex : 'employeeType',
			flex : 1,
			width : 130
		}, {
			text : 'State',
			dataIndex : 'state',
			width : 60
		}, {
			text : 'Phone',
			dataIndex : 'phone',
			flex : 1,
			width : 90
		}, {
			text : 'Corporation',
			dataIndex : 'corporationName',
			flex : 1,
			width : 160
		}],
		store : {
			model : 'CapsPay.model.eor.EorEmployee'
		},
		listeners : {
			itemclick : 'onGridRecordSelect'
		}
	}],
	listeners: {
        beforehide: function( win, opts ) {
            return false;
        }
    }
});