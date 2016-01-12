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
			xtype : 'container',
			layout : 'vbox',
			items : [
			{
				xtype : 'fieldcontainer',
				fieldLabel : 'Work Date',
				cls : 'fieldContainerCls tbLblCls',
				layout : 'hbox',
				labelSeparator : '',
				items : [ {
					xtype : 'checkbox',
					width : 20,
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					name : 'isAllWorkDates',
					fieldLabel : 'All',
					cls : 'tbLblCls',
					labelSeparator : '',
					labelAlign : 'top',
					reference : 'cbAllWorkDates',
					listeners : {
						change : 'onWorkDateChange'
					}
				}, {
					xtype : 'datefield',
					bind:{
						disabled:'{cbWorkDate.checked}'
					},
					disabled: true,
					maxWidth : 110,
					padding : '0 0 0 10',
					fieldLabel : 'From',
					cls : 'tbLblCls',
					labelSeparator : '',
					labelAlign : 'top',
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					reference : 'workStartDate',
					name : 'workStartDate'
				}, {
					xtype : 'datefield',
					bind:{
						disabled:'{cbWorkDate.checked}'
					},
					maxWidth : 110,
					fieldLabel : 'To',
					labelAlign : 'top',
					cls : 'tbLblCls',
					labelSeparator : '',
					disabled: true,
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					padding : '0 0 0 10',
					reference : 'workEndDate',
					name : 'workEndDate'
				} ]
			}, {
				xtype : 'fieldcontainer',
				fieldLabel : 'Check Date',
				cls : 'tbLblCls',
				labelSeparator : '',
				layout : 'hbox',
				items : [ {
					xtype : 'checkbox',
					width : 20,
					inputValue : 1,
					uncheckedValue : 0,
					checked : true,
					name : 'isAllCheckDates',
					labelAlign : 'top',
					reference : 'cbAllCheckDates',
					listeners : {
						change : 'onCheckDateChange'
					}
				}, {
					xtype : 'datefield',
					bind:{
						disabled:'{cbCheckDate.checked}'
					},
					maxWidth : 110,
					disabled: true,
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					padding : '0 0 0 10',
					reference : 'checkDateFrom',
					name : 'checkDateFrom'
				}, {
					xtype : 'datefield',
					bind:{
						disabled:'{cbCheckDate.checked}'
					},
					maxWidth : 110,
					disabled: true,
					format : Helper.getDefaultDateFormat(),
					//value : new Date(),
					padding : '0 0 0 10',
					reference : 'checkDateTo',
					name : 'checkDateTo'
				} ,{
					xtype : 'button',
					text : 'Search',
					cls : 'tbLblCls',
					margin : '0 0 0 10',
					listeners : {
						click : 'onSearchBtnClick'
					}
				}, {
					xtype : 'button',
					text : 'Clear',
					cls : 'tbLblCls',
					margin : '0 0 0 10',
					listeners : {
						click : 'onClearBtnClick'
					}
				}, {
					xtype : 'button',
					text : 'CSV',
					cls : 'tbLblCls',
					margin : '0 0 0 10',
					listeners : {
						click : 'onCSVBtnClick'
					}
				}]
			} ]
		}		
		],
		dockedItems:[{
			xtype : 'toolbar',
			dock:'bottom',
			layout : 'hbox',
			style:'background-color:white;',
			padding : '5 5 0 0',
			// anchor : '80%',
			items : [
			{
				xtype : 'displayfield',
				margin : '0 0 0 5',
				labelSeparator : '',
				labelCls : 'labelCls',
				reference : 'dspTotalGross',
				fieldLabel : 'Total Gross'
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				labelSeparator : '',
				labelCls : 'labelCls',
				reference : 'dspTotalCount',
				fieldLabel : 'Total Count'
			} ]
		}],
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		},/* {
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
		}, */{
			text : 'Work State',
			dataIndex : 'workState',
			flex : 1,
			minWidth : 100
		}, {
			text : 'Month To Date Gross',
			dataIndex : 'monthToDateGross',
			renderer:  Ext.util.Format.numberRenderer('0,000.00'),
			flex : 1,
			minWidth : 100
		}, {
			text : 'Month To Date Count',
			dataIndex : 'monthToDateCount',
			renderer:  Ext.util.Format.numberRenderer('0,000'),
			flex : 1,
			minWidth : 100
		} ],
		bind : {
			store : '{monthlyWageCountList}'
		},
		flex : 1,
		split : true
	}
 ],
	listeners : {
		afterrender : 'fetchMonthlyWageCountList'
	}
});