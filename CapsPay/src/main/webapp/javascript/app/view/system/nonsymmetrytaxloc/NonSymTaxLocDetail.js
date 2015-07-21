/**
 * NonSymTaxLocation detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'system-nonsymtaxlocdetail',
					title : 'Non-Symmetry Tax Location',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocDetailModel',
							'CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocDetailController',
							'CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocForm' ],
					controller : 'system-nonsymtaxloc-viewctrl',
					viewModel : {
						type : 'system-nonsymtaxloc-viewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridReference : 'nonSymTaxLocGrid',
					formReference : 'nonSymTaxLocForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						reference : 'nonSymTaxLocGrid',
						region : 'center',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'Tax Description',
							dataIndex : 'description',
							minWidth : 380,
							flex : 1
						}, {
							text : 'Location',
							dataIndex : 'locName',
							minWidth : 350,
							flex : 1
						}, {
							text : 'Location Level',
							dataIndex : 'locationLvl',
							minWidth : 350,
							flex : 1
						} ],
						bind : {
							store : '{systemNonSymTaxLoc}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'system-nonsymtaxlocform',
						url : '',// CapsPay.util.Helper.getServicePath()+'Employees.json',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'nonSymTaxLocForm'
					}

					]
				});