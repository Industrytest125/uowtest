/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 12-28-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest
private class UnitOfWorkTest {

    @isTest
    static void challengeComplete() {
        // 1. Initialize a single Unit of Work instance to scope all work
        fflib_SObjectUnitOfWork uow = new fflib_SObjectUnitOfWork(
            new Schema.SObjectType[] {
                Account.SObjectType,
                Contact.SObjectType,
                Note.SObjectType
            }
        );

        // 2. Register 100 new Accounts
        for (Integer i = 0; i < 100; i++) {
            Account a = new Account(Name = 'TestAccount' + i);
            uow.registerNew(a);

            // 3. For each Account, register 5 new Contacts and 5 Notes, linking them
            for (Integer j = 0; j < 5; j++) {
                Contact c = new Contact(LastName = 'TestContact' + i + j);
                // Register the Contact and its relationship to the Account
                uow.registerNew(c, Contact.AccountId, a);

                Note n = new Note(Title = 'TestNote' + i + j, Body = 'TestBody');
                // Register the Note and its relationship to the Contact
                uow.registerNew(n, Note.ParentId, c);
            }
        }

        // Use Test.startTest() to reset governor limits if needed, though not strictly necessary here.
        Test.startTest();

        // 4. Commit all registered operations to the database in a single transaction
        uow.commitWork();

        Test.stopTest();

        // 5. Assertions to verify the correct number of records were created
        System.assertEquals(100, [SELECT Id FROM Account].size(), 'Should have 100 accounts');
        System.assertEquals(500, [SELECT Id FROM Contact].size(), 'Should have 500 contacts (100*5)');
        System.assertEquals(500, [SELECT Id FROM Note].size(), 'Should have 500 notes (100*5)');
    }
}