/**
 * NonSymTaxLocation detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytaxlocation.NonSymmetryTaxLocation',
				{
					extend : 'Ext.form.Panel',
					xtype : 'system-nonsymmetrytaxlocation',
					title : 'Non-Symmetry Tax Location',
					requires : [
							'Ext.container.Container',
							'Ext.form.Panel',
							'CapsPay.view.adminview.system.nonsymmetrytaxlocation.NonSymmetryTaxLocationModel',
							'CapsPay.view.adminview.system.nonsymmetrytaxlocation.NonSymmetryTaxLocationController',
							'CapsPay.view.adminview.system.nonsymmetrytaxlocation.NonSymmetryTaxLocationForm' ],
					controller : 'system-nonsymmetrytaxlocation-viewctrl',
					viewModel : {
						type : 'system-nonsymmetrytaxlocation-viewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridReference : 'nonSymmetryTaxLocationGrid',
					formReference : 'nonSymmetryTaxLocationForm',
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
						modelName : 'CapsPay.model.system.NonSymmetryTaxLocation',
						reference : 'nonSymmetryTaxLocationGrid',
						region : 'center',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'nonSymmetryTaxLocation Id',
							dataIndex : 'nonSymmetryTaxLocationId',
							hidden : true,
							minWidth : 250,
							flex : 1
						}, {
							text : 'nonSymmetryTax Id',
							dataIndex : 'nonSymmetryTaxId',
							hidden : true,
							minWidth : 250,
							flex : 1
						}, {
							text : 'locationId',
							dataIndex : 'locationId',
							hidden : true,
							minWidth : 250,
							flex : 1
						}, {
							text : 'Tax Description',
							dataIndex : 'taxTypeDescription',
							minWidth : 380,
							flex : 1
						}, {
							text : 'Location',
							dataIndex : 'locationName',
							minWidth : 350,
							flex : 1
						}, {
							text : 'Location Level',
							dataIndex : 'locationLevel',
							minWidth : 350,
							flex : 1
						}, {
							text : 'Update Count',
							dataIndex : 'updateCount',
							hidden : true,
							minWidth : 250,
							flex : 1
						}  ],
						bind : {
							store : '{systemNonSymmetryTaxLocationList}'
						},
						flex : 2,
						split : true
					}, {
						xtype : 'system-nonsymmetrytaxlocationform',
						url : 'nonSymmetryTaxLocationController/saveOrUpdateNonSymmetryTaxLocation',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						permissionType : 'NonSymmetryTaxLocation',
						reference : 'nonSymmetryTaxLocationForm'
					}

					]
				});