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
						// this model name property is used to add column level filter based
						// upon model data type
						reference : 'projectContractGrid',
						modelName : 'CapsPay.model.project.ProjectContract',
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'Project Contract Id',
							minWidth : 120,
							hidden : true,
							dataIndex : 'projectContractId'
						}, {
							text : 'Contract Name',
							minWidth : 300,
							flex : 1,
							dataIndex : 'contractName'
						}, {
							text : 'Contract Type',
							minWidth : 200,
							flex : 1,
							dataIndex : 'contractType'
						}, {
							text : 'ProjectId',
							minWidth : 100,
							hidden : true,
							dataIndex : 'projectId'
						}, {
							text : 'ContractId',
							minWidth : 100,
							hidden : true,
							dataIndex : 'contractId'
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
						url : 'projectContractController/saveOrUpdateProjectContract',
						region : 'south',
						flex : 1,
						maxHeight : 150,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						isCopyContractBtn : true,
						permissionType : 'ClProjectContract',
						reference : 'projectContractForm'
					}
					
					],
					listeners:{
						afterrender : 'populateProjectContractListBasedUponProject'
					}
				});