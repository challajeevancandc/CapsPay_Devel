/**
 * Admin's setup - Deduction Limit detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductionlimits.DeductionLimitDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-deductionlimitdetail',
					title : 'Deduction Limits',
					requires : [
							'Ext.container.Container',
							'Ext.grid.filters.Filters',
							'CapsPay.view.adminview.setup.deductionlimits.DeductionLimitDetailController',
							'CapsPay.view.adminview.setup.deductionlimits.DeductionLimitDetailModel',
							'CapsPay.view.adminview.setup.deductionlimits.DeductionLimitForm' ],
					controller : 'setup-deductionlimitdetail-viewctrl',
					viewModel : {
						type : 'setup-deductionlimitdetail-viewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridReference : 'deductionLimitGrid',
					formReference : 'deductionLimitForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						region : 'center',
						xtype : 'customgrid',
						// this model name property is used to add column level filter based
						// upon model data type
						modelName : 'CapsPay.model.setup.DeductionLimit',
						reference : 'deductionLimitGrid',
						titleText : 'Deduction Limits',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'IdDeduction Limit',
							hidden : true,
							minWidth : 100,
							flex : 1,
							dataIndex : 'id'
						}, {
							text : 'Symmetry Tax Id',
							minWidth : 200,
							hidden : true,
							// flex : 1,
							dataIndex : 'symmetryTaxId'
						}, {
							text : 'Class',
							minWidth : 400,
							flex : 1,
							dataIndex : 'class'
						}, {
							text : 'Year',
							minWidth : 100,
							// flex : 1,
							dataIndex : 'year'
						}, {
							text : 'Ytd Limit',
							minWidth : 200,
							// flex : 1,
							dataIndex : 'ytdLimit'
						}, {
							text : 'Min Age For Catch Up',
							minWidth : 200,
							// flex : 1,
							dataIndex : 'minAgeForCatchUp'
						}, {
							text : 'Catch Up Limit',
							minWidth : 200,
							// flex : 1,
							dataIndex : 'catchUpLimit'
						}, {
							text : 'Update User',
							minWidth : 130,
							hidden : true,
							// flex : 1,
							dataIndex : 'updateUser'
						}, {
							text : 'updateDateTime',
							minWidth : 130,
							hidden : true,
							// flex : 1,
							dataIndex : 'updateDatetime'
						}, {
							text : 'Update Count',
							minWidth : 130,
							hidden : true,
							// flex : 1,
							dataIndex : 'updateCount'
						} ],
						bind : {
							store : '{setupDeductionLimitList}'
						},
						flex : 1
					}, {
						xtype : 'setup-deductionlimitform',
						region : 'south',
						url : '',
						flex : 2,
						maxHeight : 230,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						isCopyBtn : false,
						reference : 'deductionLimitForm'
					} ]
				});