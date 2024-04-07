Ext.define('CapsPay.model.rules.VacationAccrual', {
    extend: 'Ext.data.Model',
    fields: [{
        name: 'vacationAccrualId',
        type: 'int'
    }, {
        name: 'clientId',
        type: 'int'
    },{
        name: 'waitPeriod',
        type: 'int'
    },{
        name: 'band1Duration',
        type: 'int'
    },{
        name: 'band1AccrualHours',
        type: 'int'
    },{
        name: 'band1MaxAccrualHours',
        type: 'int'
    },{
        name: 'band2Duration',
        type: 'int'
    },{
        name: 'band2AccrualHours',
        type: 'int'
    },{
        name: 'band2MaxAccrualHours',
        type: 'int'
    },{
        name: 'band3Duration',
        type: 'int'
    },{
        name: 'band3AccrualHours',
        type: 'int'
    },{
        name: 'band3MaxAccrualHours',
        type: 'int'
    },{
        name: 'band4Duration',
        type: 'int'
    },{
        name: 'band4AccrualHours',
        type: 'int'
    },{
        name: 'band4MaxAccrualHours',
        type: 'int'
    },{
        name: 'isDeleted',
        type: 'int'
    },{
        name: 'updatedBy',
        type: 'int'
    },{
        name: 'updateCount',
        type: 'int'
    }
    ]
});