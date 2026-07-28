export class SceneManager {
  constructor() { this.state = { hero: 0, editor: 0 }; }
  update(nextState) { this.state = nextState; return this.state; }
}
