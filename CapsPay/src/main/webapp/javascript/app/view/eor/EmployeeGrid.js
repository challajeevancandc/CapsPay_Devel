Ext.define('CapsPay.view.eor.EmployeeGrid',{
	extend:'Ext.grid.Panel',
	xtype:'employeegrid',
	columns:[
	         {xtype: 'rownumberer'},
	         {text:'Corp Code',dataIndex:'CorpCode'},
	         {text:'Corp Name',dataIndex:'CorpName'},
	         {text:'DBA Name',dataIndex:'DBAName'},
	         {text:'Fed Id',dataIndex:'FedId'},
	         {text:'Address 1',dataIndex:'Address1'},
	         {text:'Address 2',dataIndex:'Address2'},
	         {text:'City',dataIndex:'City'},
	         {text:'State',dataIndex:'State'},
	         {text:'Zip',dataIndex:'Zip'},
	         {text:'Country',dataIndex:'Country'},
	         {text:'Max Pmt Amt',dataIndex:'MaxPmtAmt'},
	         {text:'Logo Path',dataIndex:'LogoPath'},
	         {text:'Export Dir',dataIndex:'ExportDir'},
	         {text:'Employer No',dataIndex:'EmployerNo'},
	         {text:'Accountmate Db',dataIndex:'AccountmateDb'},
	         {text:'Last Invoice Num',dataIndex:'LastInvoiceNum'},
	         {text:'IsActive',dataIndex:'IsActive'},
	         {text:'MasterTax Code',dataIndex:'MasterTaxCode'},
	         {text:'Force SUI Res',dataIndex:'ForceSUIRes'},
	         {text:'Update User',dataIndex:'UpdateUser'},
	         {text:'Update DateTime',dataIndex:'UpdateDateTime',flex:1}
	         
	         ]
});