/**
 * Main's inquiry - MonthlyWageCount view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.monthlywagecount.MonthlyWageCount', {
	extend : 'Ext.container.Container',
	xtype : 'inquiry-monthlywagecount',
	title : 'Monthly Wage Count',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.inquiry.monthlywagecount.MonthlyWageCountModel',
			'CapsPay.view.mainview.inquiry.monthlywagecount.MonthlyWageCountController',
			'CapsPay.view.common.CustomForm' ],
	controller : 'inquiry-monthlywagecount-viewctrl',
	viewModel : {
		type : 'inquiry-monthlywagecount-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'monthlyWageCountGrid',
	formReference : 'monthlyWageCountForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		region : 'center',
		reference : 'monthlyWageCountGrid',
		tbar : [ {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'vbox',
			items : [ {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					xtype : 'displayfield'
				},
				items : [ {
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				}, {
					fieldLabel : 'All',
				}, {
					fieldLabel : 'From',
				}, {
					fieldLabel : 'To',
					margin : '0 0 0 30',
				} ]
			}, {
				xtype : 'fieldcontainer',
				fieldLabel : 'Work Date',
				// labelWidth : 100,
				layout : 'hbox',
				defaults : {
				// padding : '0 0 0 10'
				},
				items : [ {
					xtype : 'checkbox',
					anchor : '15%',
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					name : '',
					reference : 'cbWorkDate'
				}, {
					xtype : 'datefield',
					bind:{
						disabled:'{cbWorkDate.checked}'
					},
					anchor : '10%',
					disabled: true,
					maxWidth : 200,
					margin : '0 0 0 10',
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					name : ''
				}, {
					xtype : 'datefield',
					bind:{
						disabled:'{cbWorkDate.checked}'
					},
					anchor : '10%',
					maxWidth : 200,
					disabled: true,
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					margin : '0 0 0 10',
					name : ''
				}, ]
			}, {
				xtype : 'fieldcontainer',
				fieldLabel : 'Check Date',
				// labelWidth : 100,
				layout : 'hbox',
				defaults : {
				// padding : '0 0 0 10'
				},
				items : [ {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					anchor : '15%',
					name : '',
					reference : 'cbCheckDate'
				}, {
					xtype : 'datefield',
					bind:{
						disabled:'{cbCheckDate.checked}'
					},
					anchor : '10%',
					maxWidth : 200,
					disabled: true,
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					margin : '0 0 0 10',
					name : ''
				}, {
					xtype : 'datefield',
					bind:{
						disabled:'{cbCheckDate.checked}'
					},
					anchor : '10%',
					maxWidth : 200,
					disabled: true,
					format : Helper.getDefaultDateFormat(),
					value : new Date(),
					margin : '0 0 0 10',
					name : ''
				}, ]
			} ]
		}, {
			xtype : 'button',
			text : 'Search',
			listeners : {
				click : 'onSearchBtnClick'
			}
		}, {
			xtype : 'button',
			text : 'Clear',
			listeners : {
				click : 'onClearBtnClick'
			}
		}, {
			xtype : 'button',
			text : 'CSV',
			listeners : {
				click : 'onCSVBtnClick'
			}
		}, '-' ],
		dockedItems:[{
			xtype : 'toolbar',
			dock:'bottom',
			layout : 'hbox',
			style:'background-color:white;',
			padding : '5 5 0 0',
			// anchor : '80%',
			items : [ {
				xtype : 'tbspacer',
				width : 50
			},{
				xtype : 'displayfield',
				fieldLabel : 'Total Gross'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				name : ''
			}, {
				xtype : 'tbspacer',
				width : 50
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Total Count'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				name : ''
			} ]
		}],
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Idpay Card Gross',
			dataIndex : 'id',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Work Start Date',
			dataIndex : 'workStartDate',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Work End Date',
			dataIndex : 'workEndDate',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Work State',
			dataIndex : 'workState',
			flex : 1,
			minWidth : 100,
		}, {
			text : 'Month To Date Gross',
			dataIndex : 'monthGross',
			flex : 1,
			minWidth : 100,
		}, {
			text : 'Month To Date Count',
			dataIndex : 'monthCount',
			flex : 1,
			minWidth : 100,
		} ],
		bind : {
			store : '{monthlyWageCountList}'
		},
		flex : 1,
		split : true
	}
	// {
	// xtype : 'project-projectaccruedform',
	// url : '',
	// region : 'south',
	// flex : 1,
	// split : true,
	// collapsible : true,
	// hideCollapseTool : true,
	// header : false,
	// reference : 'projectAccruedForm'
	// }
 ]
});