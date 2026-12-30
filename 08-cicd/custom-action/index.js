import * as core from '@actions/core';

try {
    const nameToGreet = core.getInput('who-we-greet');
    console.log(`Hello, ${nameToGreet}!`);
    core.setOutput('time', new Date().toTimeString());
} catch (error) {
    core.setFailed(error.message);
}