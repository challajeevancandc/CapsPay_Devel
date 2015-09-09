/**
 * Cost Code Search window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindow', {
	extend : 'Ext.window.Window',
	/*requires : [
	 			'CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsController',
	 			'CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsModel' ],
	controller : 'setup-costgroupdetails-viewctrl',
	viewModel : {
		type : 'setup-costgroupdetails-viewmodel'
	},*/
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
				name : 'tk1Val'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Tk2 Val',
				name : 'tk2Val'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Tk3 Val',
				name : 'tk3Val'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Tk4 Val',
				name : 'tk4Val'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Tk5 Val',
				name : 'tk5Val'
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
		autoScroll : true,
		// title : 'Cost Code Search',
		columns : [ {
			text : 'Description',
			dataIndex : 'description',
			minWidth : 200,
			flex : 1
		}, {
			text : 'Tk1',
			dataIndex : 'tk1',
			minWidth : 100
		}, {
			text : 'Tk2',
			dataIndex : 'tk2',
			minWidth : 100
		}, {
			text : 'Tk3',
			dataIndex : 'tk3',
			minWidth : 100
		}, {
			text : 'Tk4',
			dataIndex : 'tk4',
			minWidth : 100
		}, {
			text : 'Tk5',
			dataIndex : 'tk5',
			minWidth : 100
		}

		],
		bind : {
			store : '{costCodeList}'
		}
	}

	]

});