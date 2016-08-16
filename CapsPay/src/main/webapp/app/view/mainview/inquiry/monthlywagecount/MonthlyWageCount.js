/**
 * Main's inquiry - MonthlyWageCount view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.monthlywagecount.MonthlyWageCount', {
	extend : 'Ext.container.Container',
	xtype : 'inquiry-monthlywagecount',
	title : 'Monthly Wage Count',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.inquiry.monthlywagecount.MonthlyWageCountModel', 'CapsPay.view.mainview.inquiry.monthlywagecount.MonthlyWageCountController', 'CapsPay.view.common.CustomForm', 'Ext.grid.feature.Summary', 'CapsPay.model.inquiry.MonthlyWageCount'],
	controller : 'inquiry-monthlywagecount-viewctrl',
	viewModel : {
		type : 'inquiry-monthlywagecount-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'monthlyWageCountGrid',
	formReference : 'monthlyWageCountForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		region : 'center',
		reference : 'monthlyWageCountGrid',
		modelName : 'CapsPay.model.inquiry.MonthlyWageCount',
		features : [{
			ftype : 'summary',
			dock : 'bottom'
		}],
		tbar : [{
			xtype : 'form',
			reference : 'monthlyWageDateSearchForm',
			cls : 'monthlyCls',
			items : [{
				xtype : 'container',
				layout : 'vbox',
				items : [{
					xtype : 'fieldcontainer',
					fieldLabel : 'Work Date',
					cls : 'fieldContainerCls tbLblCls',
					layout : 'hbox',
					labelSeparator : '',
					items : [{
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
						bind : {
							disabled : '{cbWorkDate.checked}'
						},
						disabled : true,
						maxWidth : 110,
						padding : '0 0 0 10',
						fieldLabel : 'From',
						cls : 'tbLblCls',
						labelSeparator : '',
						labelAlign : 'top',
						format : Helper.getDefaultDateFormat(),
						reference : 'workStartDate',
						name : 'workStartDate'
					}, {
						xtype : 'datefield',
						bind : {
							disabled : '{cbWorkDate.checked}'
						},
						maxWidth : 110,
						fieldLabel : 'To',
						labelAlign : 'top',
						cls : 'tbLblCls',
						labelSeparator : '',
						disabled : true,
						format : Helper.getDefaultDateFormat(),
						padding : '0 0 0 10',
						reference : 'workEndDate',
						name : 'workEndDate'
					}]
				}, {
					xtype : 'fieldcontainer',
					fieldLabel : 'Check Date',
					cls : 'tbLblCls',
					labelSeparator : '',
					layout : 'hbox',
					items : [{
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
						bind : {
							disabled : '{cbCheckDate.checked}'
						},
						maxWidth : 110,
						disabled : true,
						format : Helper.getDefaultDateFormat(),
						padding : '0 0 0 10',
						reference : 'checkDateFrom',
						name : 'checkDateFrom'
					}, {
						xtype : 'datefield',
						bind : {
							disabled : '{cbCheckDate.checked}'
						},
						maxWidth : 110,
						disabled : true,
						format : Helper.getDefaultDateFormat(),
						padding : '0 0 0 10',
						reference : 'checkDateTo',
						name : 'checkDateTo'
					}, {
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
					}, {
						xtype : 'button',
						text : 'Clear Filter',
						cls : 'tbLblCls',
						margin : '0 0 0 10',
						iconCls : 'clearFilter-icon',
						iconAlign : 'left',
						scale : 'small',
						disabled : true,
						listeners : {
							click : 'onClearFilterBtnClick'
						}
					}]
				}]
			}]
		}],

		columns : [{
			xtype : 'rownumberer',
			resizable : true,
			minWidth : 40
		}, {
			text : 'Work State',
			dataIndex : 'workState',
			flex : 1,
			minWidth : 100
		}, {
			text : 'Month To Date Gross',
			dataIndex : 'monthToDateGross',
			renderer : Ext.util.Format.numberRenderer('0,000.00'),
			flex : 1,
			minWidth : 100,
			summaryType : 'sum',
			align : 'right',
			summaryRenderer : function(value, summaryData, dataIndex) {
				return Ext.String.format('<b>Total Gross: {0}</b>', Ext.util.Format.number(value, '0,000.00'));
			}
		}, {
			text : 'Month To Date Count',
			dataIndex : 'monthToDateCount',
			renderer : Ext.util.Format.numberRenderer('0,000'),
			flex : 1,
			minWidth : 100,
			summaryType : 'sum',
			align : 'right',
			summaryRenderer : function(value, summaryData, dataIndex) {
				return Ext.String.format('<b>Total Count: {0}</b>', Ext.util.Format.number(value, '0,000'));
			}
		}],
		bind : {
			store : '{monthlyWageCountList}'
		},
		flex : 1,
		split : true
	}]
/*
 * , listeners : { afterrender : 'fetchMonthlyWageCountList' }
 */
});