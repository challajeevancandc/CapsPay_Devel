Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualForm',{
    extend : 'Ext.form.Panel',
    xtype: 'rules-vacationaccrualForm',
    requires:['CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualController', 'Ext.grid.plugin.RowExpander','CapsPay.view.adminview.rules.vacationaccrual.VacationAccuralModel'],
    viewModel: {
        type: 'rules-vacationaccrual-viewmodel'
    },
    fieldDefaults : {
        labelSeparator : '',
        anchor : '100%'
    },
    items : [{
        xtype: 'box',
        margin: '0 0 15 0',
        hidden: false,
        autoEl: {
            tag: 'hr',
        }
    },{
        xtype : 'grid',
        scrollable : true,
        border: true,
        columnLines:true,
        resizable: true,
        expandable: true,
        width: '70%',
        reference : 'vacationAccrualGrid',
        plugins: [{
            ptype: 'rowexpander',
            rowBodyTpl : '<div class="vacation-history-rowexpander"></div>',
            expandOnDblClick: false,
            toggleRow : function (rowIdx, record) {
                // make a db call here to get the data
                var rowNode = this.view.getNode(rowIdx),
                    row = Ext.get(rowNode),
                    nextBd = Ext.get(row).down(this.rowBodyTrSelector),
                    hiddenCls = this.rowBodyHiddenCls,
                    record = this.view.getRecord(rowNode);
                grid = this.getCmp();
                var templateBody = Ext.get(row).down('.vacation-history-rowexpander');
                templateBody.id = 'vacation_HistoryGrid_Row-' + record.get('batchId');
                if (row.hasCls(this.rowCollapsedCls)) {
                    row.removeCls(this.rowCollapsedCls);
                    nextBd.removeCls(hiddenCls);
                    if (grid.getStore().getAt(rowIdx).dirty && rowNode.isDirty != undefined && !rowNode.isDirty) {
                        rowNode.isDirty = true;
                        delete rowNode.grid;
                    } else if (!grid.getStore().getAt(rowIdx).dirty && rowNode.isDirty != undefined && rowNode.isDirty) {
                        delete rowNode.isDirty;
                        delete rowNode.grid;
                    }
                    var paramsObject = {
                        eorEmployeeId: record.get('eorEmployeeId'),
                        clientId: Helper.getClientId()
                    }
                    var nestedStore = Helper.getStoreObject('vacationAccrualController/getVacationEmployeeDetails','CapsPay.model.rules.VacationAccrualHistory',paramsObject,false)  // this.view.getStore('vacationAccrualHistoryStore');
                    nestedStore.load(function (records, operation, success) {
                        if(success ){
                            if(records.length > 0) {
                                if (rowNode.grid == undefined) {
                                    var grid1 = Ext.create('Ext.grid.Panel', {
                                        renderTo: templateBody,
                                        requires: ['CapsPay.model.rules.VacationAccrualHistory'],
                                        enableColumnHide: false,
                                        columnLines: true,
                                        border: true,
                                        width: '70%',
                                        autoHeight: true,
                                        frame: true,
                                        overflowY: 'auto',
                                        bodyStyle: 'background-color: grey;',
                                        model: 'CapsPay.model.rules.VacationAccrualHistory',
                                        columns: [{
                                            text: 'Check Number',
                                            dataIndex: 'checkNumber',
                                            flex: 1
                                        }, {
                                            text: 'Vacation Accrued',
                                            dataIndex: 'vacationAccrued',
                                            flex: 1
                                        }, {
                                            text: 'Vacation Taken',
                                            dataIndex: 'VacationTaken',
                                            flex: 1
                                        }, {
                                            text: 'Vacation Available',
                                            dataIndex: 'VacationAvailable',
                                            flex: 1
                                        }],store : {
                                            model : 'CapsPay.model.rules.VacationAccrualHistory'
                                        }
                                    });
                                    rowNode.grid = grid1;
                                    for(var i=0;i<records.length;i++){
                                        var history = Ext.create('CapsPay.model.rules.VacationAccrualHistory');
                                        history.set('checkNumber',records[i].get('checkNumber') != "" ? records[i].get('checkNumber') : 'N/A');
                                        history.set('vacationAccrued',records[i].get('vacationAccrued'));
                                        history.set('VacationTaken',records[i].get('VacationTaken'));
                                        history.set('VacationAvailable',records[i].get('VacationAvailable'));
                                        grid1.getStore().add(history);
                                    }
                                    if (grid.getStore().getAt(rowIdx).dirty) {
                                        rowNode.isDirty = true;
                                    } else {
                                        rowNode.isDirty = false;
                                    }

        }, {
            text: 'First Name',
            dataIndex: 'firstName',
            flex : 1.3,

        }, {
            text: 'Last Name',
            dataIndex: 'lastName',
            flex : 1.3
        }, {
            text: 'Employee Type',
            flex: 1,
            dataIndex: 'employeeType'
        }, {
            text: 'Hire Date',
            flex: 0.9,
            dataIndex: 'hireDate'
        }, {
            text: 'Worked Hours',
            dataIndex: 'workedHours',
            flex: 1
        }, {
            text: 'Vacation Accrued',
            dataIndex: 'vacationAccrued',
            flex : 1.15
        }, {
            text: 'Vacation Taken',
            dataIndex: 'vacationTaken',
            flex: 1
        }, {
            text: 'Vacation Available',
            dataIndex: 'vacationAvailable',
            flex: 1.15
        }, {
            text: 'Eligible',
            flex: 0.75,
            dataIndex: 'eligible'

        }, {
            text: 'Excluded from calculation',
            dataIndex: 'isExcludeFromCalculation',
            flex : 1.6

        }],
        bind: {
            store: '{vacationAccrualFormStore}'
        }
    }]
});
