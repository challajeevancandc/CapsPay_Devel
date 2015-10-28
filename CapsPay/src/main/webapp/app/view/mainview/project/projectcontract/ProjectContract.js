/**
 * Project - ProjectContract view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectcontract.ProjectContract',
				{
					extend : 'Ext.container.Container',
					xtype : 'project-projectcontract',
					title : 'Project Contracts',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.project.projectcontract.ProjectContractModel',
							'CapsPay.view.mainview.project.projectcontract.ProjectContractController',
							'CapsPay.view.mainview.project.projectcontract.ProjectContractForm' ],
					controller : 'project-projectcontract-viewctrl',
					viewModel : {
						type : 'project-projectcontract-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'projectContractGrid',
					formReference : 'projectContractForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						reference : 'projectContractGrid',
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'Idproject Contract',
							minWidth : 120,
							hidden : true,
							dataIndex : 'id'
						}, {
							text : 'Contract Name',
							minWidth : 300,
							flex : 1,
							dataIndex : 'coontractName'
						}, {
							text : 'Contract Type',
							minWidth : 200,
							flex : 1,
							dataIndex : 'contractType'
						}, {
							text : 'Idproject',
							minWidth : 100,
							hidden : true,
							dataIndex : 'idproject'
						}, {
							text : 'Idcontract',
							minWidth : 100,
							hidden : true,
							dataIndex : 'idcontract'
						}, {
							text : 'Update Count',
							minWidth : 200,
							flex : 1,
							hidden : true,
							dataIndex : 'updateCount'
						} ],
						region : 'center',
						bind : {
							store : '{projectContractList}'
						},
						flex : 2,
						split : true
					}, {
						xtype : 'project-projectcontractform',
						url : '',
						region : 'south',
						flex : 1,
						maxHeight : 150,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						isCopyContractBtn : true,
						reference : 'projectContractForm'
					}

					]
				});