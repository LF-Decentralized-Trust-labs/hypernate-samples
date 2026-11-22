### Upcast testing information

**Run the following commands to test the upcasting:**

In the asset-transfer-basic folder
- `./gradlew clean shadowJar -x test`

In the test-network folder:
- `./test-network asset-transfer-basic up`
- `token=$(xh :8801/user/enroll id=admin secret=adminpw | jq -r .token)`
- `xh -A bearer -a $token :8801/invoke/channel1/asset-transfer-basic method=InitLedger args:='[]'`
- `xh -A bearer -a $token :8801/invoke/channel1/asset-transfer-basic method=GetAllAssets args:='[]'`

Now that we have data on the ledger we can try and modify the asset class and the create method
Add an int property to the asset as weight and add this to the CreateAsset method also.
And dont forget to increment the SchemaVersion.

Now run 
- `./gradlew clean shadowJar -x test` in the asset-transfer-basic folder
- `./bin/fablo chaincode upgrade asset-transfer-basic 0.2.0` in the test-network folder

Now make a write to register the schema to the ledger and read the upcasted data.

- `token=$(xh :8801/user/enroll id=admin secret=adminpw | jq -r .token)`
- `xh -A bearer -a $token :8801/invoke/channel1/asset-transfer-basic method=CreateAsset args:='["asset7","black","8","Kis Pista","1500","150"]'`
- `xh -A bearer -a $token :8801/invoke/channel1/asset-transfer-basic method=GetAllAssets args:='[]'`

And all the data will have a e.g. weight attribute with the value 0 

At the and run the command `./test-network asset-transfer-basic down` to purge the chaincode network