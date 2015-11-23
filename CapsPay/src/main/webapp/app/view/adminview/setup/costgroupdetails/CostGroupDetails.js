/**
 * Admin's setup - cost group details view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetails', {
	extend : 'Ext.container.Container',
	xtype : 'setup-costgroupdetails',
	title : 'Cost Group',
	requires : ['Ext.grid.filters.Filters', 
	        'CapsPay.view.adminview.setup.costgroupdetails.OverheadTypeDetail',
			'CapsPay.view.adminview.setup.costgroupdetails.CostCodeDetail',
			'CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsController',
			'CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsModel',
			'CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindow'],
	controller : 'setup-costgroupdetails-viewctrl',
	viewModel : {
		type : 'setup-costgroupdetails-viewmodel'
	},
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'north',
		maxHeight : 120,
		height : '20%',
		layout : 'vbox',
		defaults : {
			labelWidth : 100,
			width : '100%'
		},
		bodyPadding : 10,
		flex : 1,
		items : [ {
			xtype : 'container',
			margin : '0 0 5 0',
			layout : 'hbox',
			defaults : {
				labelWidth : 100
			},
			fieldDefaults :{
				labelSeparator : ''
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true, 
				forceSelection : true,
				valueField : 'costGroupId',
				displayField : 'costGroup',
				queryMode : 'local',
				bind : {
					store : '{costGroupComboList}'
				},
				name : 'costGroupId',
				reference : 'costGroupCmb',
				width : '40%',
				maxWidth : 300,
				fieldLabel : 'Cost Group',
				listeners : {
					select : 'onCostGroupSelect'
				}
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'TK1',
				width : '20%',
				maxWidth : 200,
				labelWidth : 50,
				margin : '0 0 0 10',
				reference : 'costGroupTk1Value',
				name : 'tk1Value',
				listeners : {
					specialkey : 'onTk1EnterClick'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'categoryTypeId',
				displayField : 'categoryType',
				queryMode : 'local',
				width : '30%',
				maxWidth : 250,
				labelWidth : 70,
				margin : '0 0 0 10',
				bind : {
					store : '{categoryTypeComboListByCostGroup}'
				},
				name : 'categoryTypeId',
				reference : 'categoryTypeCmb',
				fieldLabel : 'Category',
				listeners : {
					select : 'onGridCategorySelect'
				}
			}, {
				xtype : 'button',
				margin : '0 0 0 10',
				text : 'Search',
				handler : 'loadCostCode'
			} ]
		},

		{
			xtype : 'displayfield',
			name : 'description',
			labelSeparator : '',
			reference : 'costGroupDescriptionDspField',
			width : '100%',
			fieldLabel : 'Description'
		}, {
			xtype : 'displayfield',
			name : 'accountType',
			labelSeparator : '',
			reference : 'accountTypeDspField',
			width : '100%',
			fieldLabel : 'Account Type'
		}

		]
	}, {
		xtype : 'tabpanel',
		region : 'center',
		reference : 'costGroupPanel',
		items : [ {
			xtype : 'costcodedetail',
			reference : 'costCodeTab',
			title : 'Cost Codes'
		}, {
			xtype : 'overheadtypedetail',
			reference : 'overheadTypeTab',
			title : 'Overhead Types'
		} ]
	}

	],	
	listeners:{
		afterrender : 'onCostGroupViewRender'
	}
}



);