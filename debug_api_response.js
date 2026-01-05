const http = require('http');

// Helper to make requests
function makeRequest(path, method, body, token = null) {
    return new Promise((resolve, reject) => {
        const data = body ? JSON.stringify(body) : '';
        const options = {
            hostname: 'localhost',
            port: 3000,
            path: '/api' + path,
            method: method,
            headers: {
                'Content-Type': 'application/json',
                'Content-Length': data.length
            }
        };

        if (token) {
            options.headers['Authorization'] = 'Bearer ' + token;
        }

        const req = http.request(options, (res) => {
            let responseBody = '';
            res.on('data', (chunk) => responseBody += chunk);
            res.on('end', () => {
                resolve({
                    statusCode: res.statusCode,
                    body: responseBody
                });
            });
        });

        req.on('error', (e) => reject(e));
        if (data) req.write(data);
        req.end();
    });
}

async function runTest() {
    try {
        console.log('1. Attempting Login...');
        const loginRes = await makeRequest('/auth/login', 'POST', {
            email: "test_script@example.com",
            password: "password123"
        });

        if (loginRes.statusCode !== 200) {
            console.log('Login failed (User might not exist, registering...)');
            const registerRes = await makeRequest('/auth/register', 'POST', {
                username: "testuser_script",
                email: "test_script@example.com",
                password: "password123"
            });
            console.log('Register Status:', registerRes.statusCode);

            // Retry login
            console.log('Retrying Login...');
            const retryLogin = await makeRequest('/auth/login', 'POST', {
                email: "test_script@example.com",
                password: "password123"
            });
            if (retryLogin.statusCode !== 200) throw new Error('Login failed after registration');

            handleLoggedIn(JSON.parse(retryLogin.body));
        } else {
            handleLoggedIn(JSON.parse(loginRes.body));
        }

    } catch (e) {
        console.error('Test Failed:', e);
    }
}

async function handleLoggedIn(loginData) {
    const token = loginData.token;
    console.log('Login Successful. Token obtained.');
    console.log('---------------------------------------------------');

    console.log('2. Creating Task "Test Task from Script"...');
    const taskRes = await makeRequest('/tasks', 'POST', {
        title: "Test Task from Script",
        isCompleted: false
    }, token);

    console.log(`CREATE STATUS: ${taskRes.statusCode}`);
    console.log(`CREATE BODY: ${taskRes.body}`);

    if (taskRes.statusCode === 200) {
        const task = JSON.parse(taskRes.body);
        console.log('\n[SUCCESS] Task Created!');
        console.log(`ID: ${task._id || task.id}`);
        console.log(`Title: ${task.title}`);

        if (task.title === "Test Task from Script") {
            console.log('\n>>> VERIFICATION PASSED: Title matches! The "Untitled" bug is fixed. <<<');
        } else {
            console.log('\n>>> VERIFICATION FAILED: Title does not match! <<<');
        }
    } else {
        console.log('\n[FAILURE] Backend returned error.');
    }
}

runTest();
