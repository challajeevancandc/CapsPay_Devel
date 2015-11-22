/**
 * Cost Code Search window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindow', {
	extend : 'Ext.window.Window',
	//requires : [ 'Ext.grid.filters.Filters' ],
	requires : [
	 			//'CapsPay.model.setup.CostGroupDetail', 'CapsPay.model.setup.CostGroupOverHead', 'CapsPay.model.setup.CostCode',
	 			///CapsPay/src/main/webapp/javascript/app/view/adminview/setup/costgroupdetails/CostGroupDetailsController
	 			// 'Ext.grid.filters.Filters',
	 			'CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindowController',
	 			'CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindowModel' ],
	controller : 'setup-costgroupdetails-costcodesearch-viewctrl',
	viewModel : {
		type : 'setup-costgroupdetails-costcodesearch-viewmodel'
	},
	//parentViewController : null,
	xtype : 'costCodeSearchWindow',
	gridReference : 'costCodeSearchGrid',
	layout : 'border',
	align : 'center',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Cost Code Search',
	items : [ {
		region : 'north',
		height : 100,
		xtype : 'form',
		layout : 'vbox',
		items : [ {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				maxWidth : 100,
				margin : '0 0 0 10',
				labelAlign : 'top',
				labelSeparator : '',
				width : '20%'
			},
			items : [ {
				xtype : 'customtextfield',
				fieldLabel : 'Tk1 Val',
				reference : 'txtTk1Value',
				name : 'tk1Value',
				listeners : {
					specialkey : 'onEnterClick'
				}
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Tk2 Val',
				reference : 'txtTk2Value',
				name : 'tk2Value'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Tk3 Val',
				reference : 'txtTk3Value',
				name : 'tk3Value'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Tk4 Val',
				reference : 'txtTk4Value',
				name : 'tk4Value'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Tk5 Val',
				reference : 'txtTk5Value',
				name : 'tk5Value'
			} ]
		}, {
			xtype : 'button',
			text : 'Search',
			margin : '0 0 0 10',
			handler : 'onCostCodeSearchBtnClick'
		}

		]
	}, {
		region : 'center',
		xtype : 'grid',
		reference : 'costCodeSearchGrid',
		modelName : 'CapsPay.model.setup.CostCode',
		autoScroll : true,
		// title : 'Cost Code Search',
		columns : [ {
			text : 'Description',
			dataIndex : 'description',
			minWidth : 200,
			flex : 1
		}, {
			text : 'Tk1',
			dataIndex : 'tk1Value',
			minWidth : 100
		}, {
			text : 'Tk2',
			dataIndex : 'tk2Value',
			minWidth : 100
		}, {
			text : 'Tk3',
			dataIndex : 'tk3Value',
			minWidth : 100
		}, {
			text : 'Tk4',
			dataIndex : 'tk4Value',
			minWidth : 100
		}, {
			text : 'Tk5',
			dataIndex : 'tk5Value',
			minWidth : 100
		}, {
			text : 'Cost Code Id',
			dataIndex : 'costCodeId',
			hidden : true,
			minWidth : 100
		}, {
			text : 'Category Type Id',
			dataIndex : 'categoryTypeId',
			hidden : true,
			minWidth : 100
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			hidden : true,
			minWidth : 100
		}
		],
		bind : {
			store : '{costCodeSearchList}'
		},
		listeners : {
			itemdblclick : 'onGridRecordSelect'
		}
	}

	]
});