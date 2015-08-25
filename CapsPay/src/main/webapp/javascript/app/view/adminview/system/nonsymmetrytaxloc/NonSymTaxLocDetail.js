/**
 * NonSymTaxLocation detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytaxloc.NonSymTaxLocDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'system-nonsymtaxlocdetail',
					title : 'Non-Symmetry Tax Location',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.system.nonsymmetrytaxloc.NonSymTaxLocDetailModel',
							'CapsPay.view.adminview.system.nonsymmetrytaxloc.NonSymTaxLocDetailController',
							'CapsPay.view.adminview.system.nonsymmetrytaxloc.NonSymTaxLocForm' ],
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
						// this model name property is used to add column level
						// filter based upon model data type
						modelName : 'CapsPay.model.system.NonSymTaxLoc',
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
						flex : 2,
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