/**
 * SignatoryMaintenance detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-signatorymaintenancedetail',
					title : 'Signatory Maintenance',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceDetailModel',
							'CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceDetailController',
							'CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceForm'],
					controller : 'setupsignatorymaintenanceviewctrl',
					viewModel : {
						type : 'setupsignatorymaintenanceviewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridReference : 'signatoryMaintenanceGrid',
					formReference : 'signatoryMaintenanceForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						titleText : 'Signatory Maintenance',
						// gridSearchEnabled : false,
						reference:'signatoryMaintenanceGrid',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'Idsignatory',
							dataIndex : 'idsignatory',
							hidden : true
						}, {
							text : 'Ideor',
							dataIndex : 'ideor',
							hidden : true
						}, {
							text : 'Signatory Number',
							dataIndex : 'signatoryNumber',
							width : 130
						}, {
							text : 'Signatory Name',
							dataIndex : 'signatoryName',
							width : 120
						}, {
							text : 'Address 1',
							dataIndex : 'address1',
							width : 200
						}, {
							text : 'Address 2',
							dataIndex : 'address2',
							width : 200
						}, {
							text : 'City',
							dataIndex : 'city'
						}, {
							text : 'State',
							dataIndex : 'state'
						}, {
							text : 'Zip',
							dataIndex : 'zip'
						}, {
							text : 'Country',
							dataIndex : 'country'
						}, {
							text : 'Phone1',
							dataIndex : 'phone1'
						}, {
							text : 'Phone2',
							dataIndex : 'phone2'
						}, {
							text : 'Fax',
							dataIndex : 'fax'
						}, {
							text : 'Email',
							dataIndex : 'email'
						}, {
							text : 'UpdateCount',
							dataIndex : 'updateCount',
							hidden : true
						} ],
						region : 'center',
						bind : {
							store : '{setupSignatoryMaintenance}'
						},
						flex : 1,
						split : true,
						listeners : {
							itemclick : 'onGridRecordSelect'
						}
					}, {
						xtype : 'signatorymaintenanceform',
						url : 'signatoryMaintenanceController/saveOrUpdateSignatoryMaintenance',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'signatoryMaintenanceForm'
					}

					]
				});